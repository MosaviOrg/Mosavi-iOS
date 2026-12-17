//
//  GroupChatEditInfoViewController+Action.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import Foundation
import MossKit
import MossClientNet

extension GroupChatEditInfoViewController {

    func finishGroupEdit() {
        guard let groupName = nameView.nameTextField.text?.trimmed else {
            return
        }
        guard verifySensitiveContent(groupName) else {
            /* Check for sensitive words */
            MSAlert.showToast(title: "universal_name_cannot_contain_mosavi".localized)
            return
        }
        let loadingView = MSAlert.loadingToast(from: self)
        loadingView.presentAlert()
        viewModel?.inputGroupName = groupName
        viewModel?.finishEdit(completion: { [weak self] result in
            loadingView.dismissAlert()
            guard let self else { return }
            switch result {
            case .success(let entity):
                ChatILog("Finish group edit success: \(String(describing: entity))")
                if configuration.enterFrom == .create {
                    didFinishGroupCreate(entity: entity)
                } else {
                    didFinishGroupEdit(entity: entity)
                }
            case .failure(let error):
                ChatELog("Finish group edit error: \(error)")
                error.showApiErrorToast()
            }
        })
    }

    private func didFinishGroupCreate(entity: GroupMetadataEntity?) {
        // dismiss all vc, back to rootVC, and push new group chat vc
        guard let entity else { return }
        let pageConfig = ChatMessagePageConfiguration(chatId: entity.id)
        guard let messageVC = ChatMessageBaseViewController.buildMessagePage(config: pageConfig) else {
            return
        }
        navigationController?.dismiss(animated: false, completion: {
            Responder.topNavigationController?.pushViewController(messageVC, animated: true)
        })
    }

    private func didFinishGroupEdit(entity: GroupMetadataEntity?) {
        navigationController?.popViewController(animated: true)
    }

    private static var sheetVCKey: UInt8 = 0
    private var sheetVC: PhotoSelectSheetViewController? {
        get {
            objc_getAssociatedObject(self, &Self.sheetVCKey) as? PhotoSelectSheetViewController
        }
        set {
            objc_setAssociatedObject(self, &Self.sheetVCKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }

    func showAvatarPreview() {
        let previewVC = ImageEditPreviewViewController(
            pictureURL: viewModel?.avatarImageURL,
            defaultImage: avatarButton.image ?? .defaultGroupAvatar,
            targetImageSize: .avatar
        )
        previewVC.disableEdit = configuration.enterFrom == .detailViewer
        previewVC.finishBlock = { [weak self, weak previewVC] image in
            guard let self, let previewVC else { return }
            guard NetworkTool.isReachability(showToast: true) else { return }
            guard let viewModel else { return }
            previewVC.beginLoading()
            viewModel.updateAvatarImage(image: image) { [weak self, weak previewVC] result in
                guard let previewVC else { return }
                previewVC.endLoading()
                guard let self else { return }
                switch result {
                case .success:
                    self.avatarButton.image = image
                    previewVC.updateAvatar(avatarImage: image)
                case .failure:
                    MSAlert.showToast(title: "upload_crop_failed".localized)
                }
            }
        }
        navigationController?.pushViewController(previewVC, animated: true)
    }

    func showAvatarSelectSheet() {
        var config = PhotoSelectSheetViewController.Configuration.default()
        config.fromViewController = self
        config.enableTakePhoto = true
        config.enableAlbum = true
        config.targetImageSize = ImageEditPreviewViewController.TargetImageSize.avatar.size
        let sheetVC = PhotoSelectSheetViewController(config: config)
        sheetVC.delegate = self
        self.sheetVC = sheetVC
        self.present(sheetVC, animated: true)
    }
}

extension GroupChatEditInfoViewController: PhotoSelectSheetViewControllerDelegate {
    func didSelectedImage(_ image: UIImage) {
        self.avatarButton.image = image
        self.viewModel?.updateAvatarImage(image: image)
    }
}
