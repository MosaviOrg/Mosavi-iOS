//
//  MessageGroupCallModel.swift
//  MOSS
//

import MossClientDB
import MossKit

class MessageGroupCallModel: MessageModel {

    private var callerName: String?

    private var callState: ChatCallState?

    var groupCallText: String? {
        guard let callState else {
            return nil
        }
        switch callState {
        case .busy:
            return "call_group_call_not_joined_label".localized
        case .ended:
            return "message_inform_group_call_ended".localized
        case .created:
            let callerName = callerName ?? userModel.userName
            return "\(callerName) \("message_inform_group_call_started".localized)"
        default:
            return nil
        }
    }

    // MARK: - override

    override var ownerType: MessageOwnerType {
        return .system
    }

    override func updateWithEntity(entity: MessageEntity) {
        super.updateWithEntity(entity: entity)
        if let tagExtra = entity.tagExtra {
            if let callerPubkey = tagExtra.caller {
                callerName = GroupMemberOpr.shared.findGroupUserName(groupId: chatID, pubkey: callerPubkey)
            }
            if let callStateValue = tagExtra.chatCallState {
                self.callState = ChatCallState(rawValue: callStateValue)
            }
        }
    }

    let lrOffset = MessageCellBaseUI.cellLRInset + MessageCellBaseUI.avatarWH
    override func calculateLayout() {
        super.calculateLayout()
        guard let groupCallText else {
            return
        }
        layoutModel.containerTBPadding = MessageCellBaseUI.Notification.cellTBPadding
        let maxWidth = SCREEN_WIDTH - lrOffset * 2.0
        let textRect = layoutModel.notificationTextRect(text: groupCallText, maxWidth: maxWidth)
        let textHeight = ceil(textRect.height)
        let size = CGSize(width: maxWidth, height: textHeight)
        layoutModel.containerSize = size
    }
}
