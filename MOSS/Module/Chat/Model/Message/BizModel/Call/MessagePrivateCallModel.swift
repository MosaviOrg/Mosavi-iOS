//
//  MessagePrivateCallModel.swift
//  MOSS
//

import MossClientDB
import MossClientRelay
import Foundation
import MossKit

class MessagePrivateCallModel: MessageModel {

    /// ms
    var duration: TimeInterval = 0
    var durationText: String {
        let minutes = Int(duration / 1000) / 60
        let seconds = Int(duration / 1000) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    var callerPubkey: String?

    var selfIsCaller: Bool = false

    var isVideo: Bool = false

    var callState: ChatCallState = .ended

    var callText: String {
        switch callState {
        case .declined:
            return "chat_single_content_declined".localized
        case .canceled:
            return "chat_single_content_canceled".localized
        case .busy:
            // Busy records use the same text on the caller and callee sides.
            return "call_callee_missed_busy_label".localized
        case .ended:
            return "chat_single_content_duration".localized + " " + durationText
        case .timeout:
            if selfIsCaller {
                return "chat_single_content_self_timeout".localized
            } else {
                return "chat_single_content_oppo_timeout".localized
            }
        case .created:
            return "Group Call"
        }
    }

    // MARK: - override

    override var ownerType: MessageOwnerType {
        return selfIsCaller ? .`self` : .other
    }

    override var quoteText: String {
        let prefix = super.quoteText
        if isVideo {
            return prefix + "[\("message_tag_video_call".localized)]"
        } else {
            return prefix + "[\("message_tag_voice_call".localized)]"
        }
    }

    override var cellQuoteText: String {
        return quoteText
    }

    override var allowRecall: Bool {
        return false
    }

    override func updateUserModel() {
        guard let callerPubkey else {
            return
        }
        // Call messages are special: the message may be sent by the callee but must be shown on the caller side
        userID = callerPubkey
        let userEntity = UserMetadataOpr.shared.find(pubkey: userID)
        userModel.name = userEntity?.userName
        userModel.userAlias = userEntity?.userAlias
        userModel.avatarURL = userEntity?.pictureURL
        metadataFetchQueue.add(pubkey: userID, lastFetchAt: userEntity?.lastFetchAt)
    }

    override func updateWithEntity(entity: MessageEntity) {
        super.updateWithEntity(entity: entity)
        if let tagExtra = entity.tagExtra {
            callerPubkey = tagExtra.caller
            selfIsCaller = AccountServiceInstance()?.loginPubkey == tagExtra.caller
            isVideo = tagExtra.chatCallType == ChatCallType.video.rawValue
            if let chatCallState = tagExtra.chatCallState {
                callState = ChatCallState(rawValue: chatCallState) ?? .ended
            } else {
                callState = .ended
            }
            duration = TimeInterval(tagExtra.duration ?? 0)
            updateUserModel()
        }
    }

    let maxWidth = ceil(SCREEN_WIDTH * 0.70)
    let minHeight = MessageCellBaseUI.Text.minHeight
    let angleWidth = MessageCellBaseUI.Text.angleWidth
    let textEdgeInset = MessageCellBaseUI.Text.edgeInset
    let iconWH = MessageCellBaseUI.Call.iconWH
    let lrOffset = MessageCellBaseUI.Call.lrOffset

    override func calculateLayout() {
        super.calculateLayout()
        layoutModel.containerAvatarOffset = angleWidth
        let maxTextWidth = maxWidth - iconWH - lrOffset * 2.0 - angleWidth
        let textSize = layoutModel.textRect(text: callText, maxWidth: maxTextWidth).size
        let width = ceil(textSize.width) + iconWH + lrOffset * 2.0 + angleWidth
        let height = max(minHeight, ceil(textSize.height) + textEdgeInset * 2.0)
        layoutModel.containerSize = .init(width: width, height: height)
    }
}
