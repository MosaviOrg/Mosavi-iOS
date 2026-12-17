//
//  ChatRemarkContext.swift
//  MOSS
//

import MossClientNet
import MossClientDB
import MossClientRelay
import UIKit
import MossKit

struct ChatRemarkTexts {
    let desc: String
    let namePrefix: String
}

struct ChatRemarkContext {
    let chatId: String
    let displayName: String
    let currentRemark: String?
    let avatarURL: URL?
    let avatarPlaceholder: UIImage?
    let maxLength: Int
    let texts: ChatRemarkTexts
    let saveRemark: (String?) -> Void
}

extension ChatRemarkContext {
    static func group(_ entity: GroupMetadataEntity) -> ChatRemarkContext {
        let groupName = entity.name ?? entity.id
        return ChatRemarkContext(
            chatId: entity.id,
            displayName: groupName,
            currentRemark: entity.remark,
            avatarURL: entity.avatarURL,
            avatarPlaceholder: .defaultGroupAvatar,
            maxLength: 32,
            texts: ChatRemarkTexts(
                desc: "group_remark_desc".localized,
                namePrefix: "group_edit_info_group_name".localized + ":"
            ),
            saveRemark: { remark in
                guard let keyPair = AccountServiceInstance()?.keyPair else {
                    return
                }
                try? GroupMetadataOpr.shared.updateExtraInfo(id: entity.id, remark: remark)
                let sendChatExtAttr = SendChatExtAttr(keyPair: keyPair)
                sendChatExtAttr.sendEvent(recipient: entity.id, remark: remark)
                extensionService.updateExtensionChat(key: entity.id, alias: remark ?? "")
            }
        )
    }

    static func channel(_ entity: ChannelMetadataEntity) -> ChatRemarkContext {
        return ChatRemarkContext(
            chatId: entity.id,
            displayName: entity.name,
            currentRemark: entity.remark,
            avatarURL: entity.avatarURL,
            avatarPlaceholder: .defaultChannelAvatar,
            maxLength: 32,
            texts: ChatRemarkTexts(
                desc: "channel_profile_remark_visible_only_to_you_tip".localized,
                namePrefix: "channel_create_channel_name_input_label".localized + ":"
            ),
            saveRemark: { remark in
                guard let keyPair = AccountServiceInstance()?.keyPair else {
                    return
                }
                try? ChannelMetadataOpr.shared.updateExtraInfo(id: entity.id, remark: remark)
                let sendChatExtAttr = SendChatExtAttr(keyPair: keyPair)
                sendChatExtAttr.sendEvent(recipient: entity.id, remark: remark)
                extensionService.updateExtensionChat(key: entity.id, alias: remark ?? "")
            }
        )
    }
}
