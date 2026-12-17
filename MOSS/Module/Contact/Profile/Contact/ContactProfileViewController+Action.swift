//
//  ContactProfileViewController+Action.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import Foundation

extension ContactProfileViewController {

    @objc func moreButtonAction() {
        let settingsVC = ProfileSettingsViewController(pubkey: pubkey)
        navigationController?.pushViewController(settingsVC, animated: true)
    }
    
    @objc func enterProfileAvatarPage(avatarImage: UIImage) {
        let imagePreviewVC = ImageEditPreviewViewController(pictureURL: userEntity?.pictureURL,
                                                            defaultImage: avatarImage)
        imagePreviewVC.disableEdit = true
        navigationController?.pushViewController(imagePreviewVC, animated: true)
    }

    func enterAboutDetailPage() {
        let aboutDetailVC = ProfileAboutDetailViewController(userEntity: userEntity)
        navigationController?.pushViewController(aboutDetailVC, animated: true)
    }

    func enterSendRequestPage() {
        ContactServiceInstance()?.checkAndPushSendRequest(with: pubkey)
    }
    
    func enterConfirmRequestPage() {
        let confirmVC = ContactConfirmViewController(pubkey: pubkey)
        confirmVC.modalPresentationStyle = .fullScreen
        present(confirmVC, animated: true)
    }

    func enterMessagePage() {
        let config = PushMessageConfiguration(chatId: pubkey)
        ChatServiceInstance()?.pushChatMessage(config: config)
    }

    func beginCall() {
        let relationship = ContactRelationshipOpr.shared.getRelationship(with: pubkey)
        if relationship.contains(.blockedFromMe) {
            MSAlert.showAlert(title: "chat_panel_self_blocked_desc".localized)
        } else if relationship.contains(.blockedFromOther) || relationship.contains(.deletedFromOther) {
            MSAlert.showAlert(title: "chat_panel_oppo_blocked_desc".localized)
        } else {
            showCallSheet()
        }
    }

    func enterMomentsPage() {
        MomentsServiceInstance?.pushUserMomentsPage(pubkey: pubkey)
    }
}

extension ContactProfileViewController {
    private func showCallSheet() {
        MSSheet.showSheetWithoutTitle(from: self) { sheet in
            sheet.addItemView(
                title: "chat_panel_voice".localized,
                dismissAnimated: false
            ) { [weak self] in
                self?.startChatCall(isVideo: false)
            }
            sheet.addItemView(
                title: "chat_panel_video".localized,
                dismissAnimated: false
            ) { [weak self] in
                self?.startChatCall(isVideo: true)
            }
            sheet.addSeparatorView()
            sheet.addCancelItemView()
        }
    }

    private func startChatCall(isVideo: Bool) {
        ChatCallServiceInstance.startDMCall(pubkey: pubkey, isVideo: isVideo)
    }
}
