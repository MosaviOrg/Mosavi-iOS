//
//  ChatMessageBaseViewController+Photo.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import CoreLocation
import Foundation
import HXPhotoPicker
import Photos
import MossKit

extension ChatMessageBaseViewController: PhotoPickerControllerDelegate, CameraViewControllerDelegate {

    // MARK: - Picker UI
    func showAlbumPicker() {
        AudioPlayer.shared.stopPlayingAudio()
        var config = PhotoTools.getWXPickerConfig()
        config.navigationBarIsTranslucent = false
        config.photoList.isShowFilterItem = false
        config.photoList.allowAddCamera = false
        config.modalPresentationStyle = .fullScreen
        config.editor.toolsView.toolOptions = editorToolOptions
        config.previewView.disableFinishButtonWhenNotSelected = false
        let picker = PhotoPickerController(picker: config, delegate: self)
        present(picker, animated: true)
    }

    func showCameraPicker() {
        AudioPlayer.shared.stopPlayingAudio()
        var config = CameraConfiguration()
        config.modalPresentationStyle = .fullScreen
        config.videoMaxZoomScale = 3.0
        config.editor.toolsView.toolOptions = editorToolOptions
        config.isSaveSystemAlbum = true
        let picker = CameraViewController(config: config, type: .all)
        picker.delegate = self
        let nav = UINavigationController(rootViewController: picker)
        nav.modalPresentationStyle = .fullScreen
        present(nav, animated: true)
    }

    private var editorToolOptions: [EditorConfiguration.ToolsView.Options] {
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

    // MARK: - Delegate

    func pickerController(
        _ pickerController: PhotoPickerController,
        didFinishSelection result: PickerResult
    ) {
        guard !performBeforeSending() else {
            return
        }
        Task {
            let isOriginal = result.isOriginal
            do {
                for photoAsset in result.photoAssets {
                    switch photoAsset.mediaType {
                    case .photo:
                        try await _sendImage(photoAsset: photoAsset, isOriginal: isOriginal)
                    case .video:
                        try await _sendVideo(photoAsset: photoAsset, isOriginal: isOriginal)
                    }
                }
            } catch {
                // Keep the behavior of ending the batch after the first send failure, and record the previously unhandled error.
                ChatELog("MessageBaseVC send selected media failed: \(error)")
            }
        }
    }

    func pickerController(didCancel pickerController: PhotoPickerController) {
        ChatILog("MessageBaseVC pickerController didCancel")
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
            maxFileSize = AppSettings.Chat.maxMbOfMsgImage * 1000 * 1000
        case .video:
            maxFileSize = AppSettings.Chat.maxMbOfMsgVideo * 1000 * 1000
        }

        let fileSize = photoAsset.fileSize
        if fileSize > maxFileSize, let id = photoAsset.phAsset?.localIdentifier {
            ChatELog("MessageBaseVC shouldSelectedAsset mediaType: \(mediaType) file size: \(fileSize) is too large, maxFileSize: \(maxFileSize)")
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
        let id = photoAsset.phAsset?.localIdentifier
        if let id, disableAssetIds.contains(id) {
            return false
        }
        return true
    }

    func cameraViewController(
        _ cameraViewController: any CameraViewControllerProtocol,
        didFinishWithResult result: CameraController.Result,
        phAsset: PHAsset?,
        location: CLLocation?
    ) {
        Task {
            guard let phAsset else {
                return
            }
            do {
                let photoAsset = PhotoAsset(asset: phAsset)
                switch result {
                case .image(let image):
                    ChatILog("cameraViewController didFinishWithResult image \(image) phAsset: \(phAsset)")
                    try await _sendImage(photoAsset: photoAsset, isOriginal: true)
                case .video(let url):
                    ChatILog("cameraViewController didFinishWithResult video \(url) phAsset: \(phAsset)")
                    try await _sendVideo(photoAsset: photoAsset, isOriginal: true)
                }
            } catch {
                ChatELog("MessageBaseVC sendImage/Video error: \(error)")
            }
        }
    }

    func cameraViewController(didCancel cameraViewController: CameraViewControllerProtocol) {
        ChatILog("MessageBaseVC cameraViewController didCancel")
    }

    // MARK: - Public

    public func sendImage(image: UIImage) {
        let photoAsset = PhotoAsset(image: image)
        Task {
            do {
                ChatILog("MessageBaseVC sendImage image \(image)")
                try await _sendImage(photoAsset: photoAsset, isOriginal: true)
            } catch {
                ChatELog("MessageBaseVC sendImage error: \(error)")
            }
        }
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

    @discardableResult
    private func _sendImage(photoAsset: PhotoAsset, isOriginal: Bool) async throws -> MessageEntity? {
        guard !performBeforeSending() else {
            return nil
        }
        let asset: AssetURLResult = try await photoAsset.object()
        let fullPath = asset.url.path
        let relativePath = FileManager.getRelativePath(fullPath)

        return try manager?.sender.sendImage(url: relativePath, size: photoAsset.imageSize, sendOriginal: isOriginal)
    }

    @discardableResult
    private func _sendVideo(photoAsset: PhotoAsset, isOriginal: Bool) async throws -> MessageEntity? {
        guard !performBeforeSending() else {
            return nil
        }
        let asset: AssetURLResult = try await photoAsset.object()
        let fullPath = asset.url.path
        let relativePath = FileManager.getRelativePath(fullPath)
        let duration = Int(photoAsset.videoDuration * 1000)

        return try manager?.sender.sendVideo(
            url: relativePath,
            size: photoAsset.imageSize,
            duration: duration,
            localIdentifier: photoAsset.phAsset?.localIdentifier,
            sendOriginal: isOriginal
        )
    }

    private func alertMaxFileSize() {
        MSAlert.showSingleAlert(
            title: "img_video_too_large_title_ios".localized,
            message: "img_video_too_large_content_ios".localized,
            actionTitle: "universal_ok_button".localized
        )
    }
}
