//
//  ChannelEditInfoViewController+Action.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import UIKit
import ObjectiveC
import MossKit
import MossClientNet

extension ChannelEditInfoViewController {
    @objc
    func channelAvatarButtonAction() {
        if configuration.enterFrom == .create {
            showAvatarSelectSheet()
        } else {
            showAvatarPreview()
        }
    }

    @objc
    func channelCreateButtonAction() {
        finishChannelEdit()
    }

    func finishChannelEdit() {
        let channelName = channelNameValue().trimmed
        guard !channelName.isEmpty else {
            return
        }
        let channelIntroduction = channelIntroductionValue().trimmed
        guard verifySensitiveContent(channelName),
              verifySensitiveContent(channelIntroduction) else {
            MSAlert.showToast(title: "channel_create_channel_name_desc_mosavi_variant_toast".localized)
            return
        }
        guard let viewModel else {
            MSAlert.showToast(title: "universal_operation_error_retry".localized)
            return
        }
        updateDraftFromInputs()
        beginLoading()
        viewModel.finishEdit { [weak self] result in
            guard let self else { return }
            self.endLoading()
            switch result {
            case .success(let entity):
                didFinishChannelEdit(entity: entity)
            case .failure(let error):
                error.showApiErrorToast()
            }
        }
    }

    private func didFinishChannelEdit(entity: ChannelMetadataEntity?) {
        switch configuration.enterFrom {
        case .create:
            guard let entity else { return }
            let config = PushMessageConfiguration(chatId: entity.id)
            ChatServiceInstance()?.pushChatMessage(config: config)
            MSAlert.showToast(
                from: ChatService.topNavigationController,
                title: "channel_create_channel_success_toast".localized
            )
            removeCreateFlowFromNavigationStackIfNeeded()
            presentAddMemberPageAfterCreateIfNeeded(channelId: entity.id)
        case .detailEditor:
            MSAlert.showToast(title: "universal_done_button".localized)
            navigationController?.popViewController(animated: true)
        case .detailViewer:
            break
        }
    }

    /// After creation succeeds, silently remove the creation flow pages when entering the chat page
    /// - Note: Only runs after the chat page has been pushed successfully, so the navigation stack is not modified by mistake in abnormal cases.
    private func removeCreateFlowFromNavigationStackIfNeeded() {
        guard let navigationController = ChatService.topNavigationController ?? self.navigationController else {
            return
        }
        DispatchQueue.main.async { [weak navigationController] in
            guard let navigationController else { return }
            guard navigationController.topViewController is ChatMessageBaseViewController else {
                return
            }
            let origin = navigationController.viewControllers
            let filtered = origin.filter { vc in
                if vc === navigationController.topViewController {
                    return true
                }
                return !(vc is ChannelGuideViewController || vc is ChannelEditInfoViewController)
            }
            guard filtered.count != origin.count else {
                return
            }
            navigationController.setViewControllers(filtered, animated: false)
        }
    }

    /// After creating a channel, automatically present the add-member page when entering the chat page
    private func presentAddMemberPageAfterCreateIfNeeded(channelId: String) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { [weak self] in
            guard let self else { return }
            guard let navigationController = ChatService.topNavigationController ?? self.navigationController else {
                return
            }
            guard navigationController.presentedViewController == nil else {
                return
            }
            guard let messageVC = navigationController.topViewController as? ChatMessageChannelViewController else {
                return
            }
            guard messageVC.channelId == channelId else {
                return
            }
            let addMemberVC = ChannelAddMemberViewController(channelId: channelId)
            let channelNav = ChatBaseNavigationController(rootViewController: addMemberVC)
            navigationController.present(channelNav, animated: true)
        }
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
            defaultImage: viewModel?.avatarPreviewImage ?? .defaultChannelAvatar,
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
                    self.setAvatarPreview(image: image)
                    self.updateDraftFromInputs()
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
        present(sheetVC, animated: true)
    }
}

extension ChannelEditInfoViewController: PhotoSelectSheetViewControllerDelegate {
    func didSelectedImage(_ image: UIImage) {
        setAvatarPreview(image: image)
        viewModel?.updateAvatarImage(image: image)
        updateDraftFromInputs()
    }
}
