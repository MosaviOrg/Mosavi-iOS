//
//  MomentsPublishService+Photo.swift
//  MOSS
//

import MossClientUI
import HXPhotoPicker
import Photos
import MossKit

extension MomentsPublishService {

    static func presentCamera(delegate: CameraViewControllerDelegate, allowAddVideo: Bool) {
        let captureType: CameraController.CaptureType = allowAddVideo ? .all : .photo
        var config = CameraConfiguration()
        config.modalPresentationStyle = .fullScreen
        config.videoMaxZoomScale = 3.0
        config.editor.toolsView.toolOptions = editorToolOptions
        config.isSaveSystemAlbum = true
        let picker = CameraViewController(config: config, type: captureType)
        picker.delegate = delegate
        let nav = UINavigationController(rootViewController: picker)
        nav.modalPresentationStyle = .fullScreen
        topNav?.present(nav, animated: true)
    }

    static func presentPhotoLibrary(
        delegate: PhotoPickerControllerDelegate,
        allowAddVideo: Bool,
        maximumSelectedPhotoCount: Int = PublishMaximumSelectedPhotoCount
    ) {
        var config = PhotoTools.getWXPickerConfig()
        config.navigationBarIsTranslucent = false
        config.modalPresentationStyle = .fullScreen
        config.allowSelectedTogether = false
        config.maximumSelectedPhotoCount = maximumSelectedPhotoCount
        config.maximumSelectedVideoCount = PublishMaximumSelectedVideoCount
        // Keep GIF assets so they are not converted to static images after selection.
        config.selectOptions = [.photo, .gifPhoto]
        if allowAddVideo {
            config.selectOptions.insert(.video)
        }

        config.photoList.isShowFilterItem = false
        config.photoList.allowAddCamera = false
        config.photoList.bottomView.isHiddenOriginalButton = true
        config.photoList.cell.isHiddenSingleVideoSelect = false

        config.previewView.bottomView.isHiddenOriginalButton = true
        config.previewView.disableFinishButtonWhenNotSelected = false

        config.editor.toolsView.toolOptions = editorToolOptions
        let picker = PhotoPickerController(
            picker: config,
            delegate: delegate
        )
        topNav?.present(picker, animated: true)
    }

    static private var editorToolOptions: [EditorConfiguration.ToolsView.Options] {
        let graffiti = EditorConfiguration.ToolsView.Options(
            imageType: HX.imageResource.editor.tools.graffiti,
            type: .graffiti
        )
        let time = EditorConfiguration.ToolsView.Options(
            imageType: HX.imageResource.editor.tools.video,
            type: .time
        )
        let text = EditorConfiguration.ToolsView.Options(
            imageType: HX.imageResource.editor.tools.text,
            type: .text
        )
        let cropSize = EditorConfiguration.ToolsView.Options(
            imageType: HX.imageResource.editor.tools.cropSize,
            type: .cropSize
        )
        let mosaic = EditorConfiguration.ToolsView.Options(
            imageType: HX.imageResource.editor.tools.mosaic,
            type: .mosaic
        )
        return [graffiti, time, text, cropSize, mosaic]
    }

    static func getPhotoAsset(
        localIdentifier: String? = nil,
        localPath: String? = nil,
        mediaType: PhotoAsset.MediaType
    ) -> PhotoAsset? {
        guard let localPath, let localIdentifier else {
            return nil
        }
        let localURL = URL(fileURLWithPath: FileManager.getAbsolutePath(localPath))
        let photoAsset = PhotoAsset(localIdentifier: localIdentifier)
        switch mediaType {
        case .photo:
            let localImageAsset = LocalImageAsset(imageURL: localURL)
            photoAsset.mediaType = .photo
            photoAsset.mediaSubType = .image
            photoAsset.localImageAsset = localImageAsset
        case .video:
            let localVideoAsset = LocalVideoAsset(localVideo: localURL)
            photoAsset.mediaType = .video
            photoAsset.mediaSubType = .localVideo
            photoAsset.localVideoAsset = localVideoAsset
        }
        return photoAsset
    }
}

extension MomentsPublishService: CameraViewControllerDelegate, PhotoPickerControllerDelegate {
    func cameraViewController(
        _ cameraViewController: CameraViewControllerProtocol,
        didFinishWithResult result: CameraController.Result,
        phAsset: PHAsset?,
        location: CLLocation?
    ) {
        guard let phAsset else { return }
        MMILog("MomentsPublishService cameraViewController didFinishWithResult: \(result)")
        Task { @MainActor in
            // Save publish draft
            let photoAsset = PhotoAsset(asset: phAsset)
            await savePhotoDraft(photoAssets: [photoAsset])
            presentPublishPage()
        }
    }

    func cameraViewController(didCancel cameraViewController: CameraViewControllerProtocol) {
        MMILog("Moments publish cameraViewController didCancel")
        clearPublish()
    }

    func pickerController(
        _ pickerController: PhotoPickerController,
        didFinishSelection result: PickerResult
    ) {
        MMILog("Moments publish pickerController didFinishSelection: \(result)")
        Task { @MainActor in
            // Save publish draft
            await savePhotoDraft(photoAssets: result.photoAssets)
            presentPublishPage()
        }
    }

    /// if file size is too large, disable it
    func pickerController(
        _ pickerController: PhotoPickerController,
        shouldSelectedAsset photoAsset: PhotoAsset,
        atIndex: Int
    ) -> Bool {
        let maxFileSize: Int
        let mediaType = photoAsset.mediaType
        switch mediaType {
        case .photo:
            maxFileSize = AppSettings.Moments.maxMbOfImage * 1000 * 1000
        case .video:
            maxFileSize = AppSettings.Moments.maxMbOfVideo * 1000 * 1000
        }

        let fileSize = photoAsset.fileSize
        if fileSize > maxFileSize, let id = photoAsset.phAsset?.localIdentifier {
            MMILog("Moments publish pickerController shouldSelectedAsset mediaType: \(mediaType) file size: \(fileSize) is too large, maxFileSize: \(maxFileSize)")
            disableAssetIds.append(id)
            alertMaxFileSize()
            return false
        }
        return true
    }
    /// if asset id in disableAssetIds, it will not be selected
    func pickerController(
        _ pickerController: PhotoPickerController,
        canSelectAsset photoAsset: PhotoAsset
    ) -> Bool {
        if let id = photoAsset.phAsset?.localIdentifier, disableAssetIds.contains(id) {
            return false
        }
        return true
    }

    func pickerController(didCancel pickerController: PhotoPickerController) {
        MMILog("Moments publish pickerController didCancel")
        clearPublish()
    }

    // MARK: - Private

    private static var disableAssetIdsKey: UInt8 = 0

    /// if asset id in disableAssetIds, it will not be selected
    private var disableAssetIds: [String] {
        get {
            return objc_getAssociatedObject(self, &Self.disableAssetIdsKey) as? [String] ?? []
        }
        set {
            objc_setAssociatedObject(self, &Self.disableAssetIdsKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }

    private func alertMaxFileSize() {
        MSAlert.showSingleAlert(
            title: "img_video_too_large_title_ios".localized,
            message: "img_video_too_large_content_ios".localized,
            actionTitle: "universal_ok_button".localized
        )
    }
}
