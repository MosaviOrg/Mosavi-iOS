//
//  TeamProfileViewController+Action.swift
//  MOSS
//

import MossClientUI

extension TeamProfileViewController {

    @objc func enterProfileAvatarPage(avatarImage: UIImage) {
        let imagePreviewVC = ImageEditPreviewViewController(pictureURL: teamEntity?.avatarURL,
                                                            defaultImage: avatarImage)
        imagePreviewVC.disableEdit = true
        navigationController?.pushViewController(imagePreviewVC, animated: true)
    }

    func enterMessagePage() {
        guard let chatId = teamEntity?.id else {
            return
        }
        let config = PushMessageConfiguration(chatId: chatId)
        ChatServiceInstance()?.pushChatMessage(config: config)
    }

}
