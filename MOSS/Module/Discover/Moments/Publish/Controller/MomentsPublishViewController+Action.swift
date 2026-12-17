//
//  MomentsPublishViewController+Action.swift
//  MOSS
//

import MossClientUI
import HXPhotoPicker
import MossKit
import Photos
import MossClientNet

extension MomentsPublishViewController {
    func showAddSheet() {
        MMILog("Moments publish showAddSheet")
        let cameraTitle = viewModel.allowAddVideo ? "chat_panel_camera".localized : "media_upload_camera".localized
        MSSheet.showSheetWithoutTitle(from: self) { sheet in
            sheet.addItemView(
                title: cameraTitle,
                dismissAnimated: false
            ) { [weak self] in
                self?.presentCamera()
            }
            sheet.addItemView(
                title: "media_upload_album".localized,
                dismissAnimated: false
            ) { [weak self] in
                self?.presentPhotoLibrary()
            }
            sheet.addSeparatorView()
            sheet.addCancelItemView()
        }
    }

    func cancel() {
        MMILog("Moments publish cancel button clicked")
        isPublish = false
        // No text entered and no image/video selected; close directly
        if viewModel.isDraftEmpty {
            MomentsPublishService.deleteDraft()
            self.dismiss(animated: true)
            return
        }
        MSAlert.showAlert(
            title: "moments_compose_keep_edit_popup_content".localized,
            leftActionTitle: "moments_compose_keep_edit_discard_btn".localized,
            rightActionTitle: "moments_compose_keep_edit_save_btn".localized,
            rightActionColor: .textColorMoments,
            leftHandler: { [weak self] in
                guard let self else { return }
                MomentsPublishService.deleteDraft()
                self.dismiss(animated: true)
            },
            rightHandler: { [weak self] in
                guard let self else { return }
                self.saveDraft()
                self.dismiss(animated: true)
            }
        )
    }

    func publish() {
        MMILog("Moments publish publish button clicked")
        isPublish = true
        guard momentsPublishService?.checkPublishable() == true else {
            MSAlert.showToast(title: "moments_post_limit_unsent_toast".localized)
            return
        }
        guard NetworkTool.isReachability(showToast: true) == true else {
            return
        }
        guard viewModel.checkInputText() else {
            MSAlert.showToast(title: "moments_compose_text_too_long_toast".localized)
            return
        }
        let draft = viewModel.transformDraft()
        momentsPublishService?.pulish(draft: draft)
        self.dismiss(animated: true)
    }

    func presentCamera() {
        MMILog("Moments publish presentCamera")
        MomentsPublishService.presentCamera(delegate: self, allowAddVideo: viewModel.allowAddVideo)
    }

    func presentPhotoLibrary() {
        let maximumSelectedPhotoCount = PublishMaximumSelectedPhotoCount - viewModel.mediaList.count
        MMILog("Moments publish presentPhotoLibrary, maximumSelectedPhotoCount: \(maximumSelectedPhotoCount)")
        MomentsPublishService.presentPhotoLibrary(
            delegate: self,
            allowAddVideo: viewModel.allowAddVideo,
            maximumSelectedPhotoCount: maximumSelectedPhotoCount
        )
    }
}

extension MomentsPublishViewController: CameraViewControllerDelegate, PhotoPickerControllerDelegate {
    func cameraViewController(
        _ cameraViewController: CameraViewControllerProtocol,
        didFinishWithResult result: CameraController.Result,
        phAsset: PHAsset?,
        location: CLLocation?
    ) {
        guard let phAsset else { return }
        Task { @MainActor in
            let photoAsset = PhotoAsset(asset: phAsset)
            await viewModel.appendAsset(photoAsset)
            listView.reloadData()
        }
    }

    func cameraViewController(didCancel cameraViewController: CameraViewControllerProtocol) {
        MMILog("Moments publish cameraViewController didCancel")
    }

    func pickerController(
        _ pickerController: PhotoPickerController,
        didFinishSelection result: PickerResult
    ) {
        Task { @MainActor in
            await viewModel.appendAssets(result.photoAssets)
            listView.reloadData()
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
