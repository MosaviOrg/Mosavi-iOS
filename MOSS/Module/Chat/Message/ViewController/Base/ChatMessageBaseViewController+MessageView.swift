//
//  ChatMessageBaseViewController+MessageView.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import Foundation
import SDWebImage
import MossNostrKit

extension ChatMessageBaseViewController: ChatMessageViewDelegate {

    func messageData() -> [MessageModel] {
        return manager?.data ?? []
    }

    func messageBeginPullRefresh() {
        if manager?.fetcher.pulling == true {
            return
        }
        // With the list inverted, the latest message has been reached; disable pull-more for newer messages.
        if manager?.fetcher.reachTop == true {
            messageView.endHeaderPullRefresh(count: 0, hasMore: false)
        }
        manager?.fetcher.pullmore()
    }

    func messageBeginLoadMore() {
        if manager?.fetcher.loading == true {
            return
        }
        // With the list inverted, the oldest message has been reached; disable load-more for history messages.
        if manager?.fetcher.reachEnd == true {
            messageView.endFooterLoadMore(count: 0, hasMore: false)
        }
        manager?.fetcher.loadmore()
    }

    func messageViewEndEditing() {
        chatBar.cancelFirstResponder()
    }

    func messageViewDidChangedTopCell(topCellModel: MessageModel) {
        dateTip.date = topCellModel.date
    }

    func messageAvatarDidTapped(model: MessageModel) {
        ChatILog("messageAvatarDidTapped: \(model.userID)")
        if chatEntity?.type == .team {
            moreButtonAction()
            return
        }
        ContactServiceInstance()?.pushContactProfile(with: model.userID)
    }

    func messageAvatarDidLongPressed(model: MessageModel) {
        ChatILog("messageAvatarDidLongPressed: \(model.userID)")
        guard chatEntity?.type == .group || chatEntity?.type == .channel else {
            return
        }
        // Add user mention
        if AccountServiceInstance()?.loginPubkey == model.userID {
            return
        }
        let pubkeyList = [model.userID]
        var userName = ""
        if let alias = model.userModel.memberAlias, alias.count > 0 {
            userName = alias
        } else if let name = model.userModel.name, name.count > 0 {
            userName = name
        } else {
            userName = NostrUtils.shortenPubkey(model.userModel.pubkey)
        }
        let nameList = [userName]
        chatBar.addMentionMembers(pubkeyList: pubkeyList, nameList: nameList)
        chatBar.textView.becomeFirstResponder()
    }

    func messageCellDidTapped(cell: ChatMessageBaseCell) {
        guard let model = cell.cellModel else {
            return
        }
        ChatILog("messageCellDidTapped: \(model.messageID) type: \(model.messageType)")
        handleMessageCellTapped(cell: cell, model: model)
    }

    private func handleMessageCellTapped(cell: ChatMessageBaseCell, model: MessageModel) {
        switch model.messageType.semanticType {
        case .contact, .groupCard, .channelCard, .image, .video, .voice:
            handleMessageCardOrMediaTapped(cell: cell, model: model)
        case .dmCall, .file:
            handleMessageBusinessTapped(model: model)
        default:
            break
        }
    }

    private func handleMessageCardOrMediaTapped(cell: ChatMessageBaseCell, model: MessageModel) {
        switch model.messageType.semanticType {
        case .contact:
            if let contactModel = model as? MessageContactModel,
               let publicKey = contactModel.contactPubkey {
                ContactServiceInstance()?.pushContactProfile(with: publicKey.hex)
            }
        case .groupCard:
            if let groupCardModel = model as? MessageGroupCardModel {
                enterGroupRequest(groupCardModel: groupCardModel)
            }
        case .channelCard:
            if let channelCardModel = model as? MessageChannelCardModel {
                enterChannelApplyRequest(channelCardModel: channelCardModel)
            }
        case .image, .video:
            openPhotoBrowser(cell: cell, model: model)
        case .voice:
            if let voiceModel = model as? MessageVoiceModel {
                playVoice(with: voiceModel)
            }
        default:
            break
        }
    }

    private func handleMessageBusinessTapped(model: MessageModel) {
        switch model.messageType.semanticType {
        case .dmCall:
            if let callModel = model as? MessagePrivateCallModel {
                beginCall(isVideo: callModel.isVideo)
            }
        case .file:
            fileCellDidTapped(model: model)
        default:
            break
        }
    }

    func messageCellDidDoubleTapped(cell: ChatMessageBaseCell) {
        guard let model = cell.cellModel else {
            return
        }
        ChatILog("messageCellDidDoubleTapped: \(model.messageID) type: \(model.messageType)")
        switch model.messageType {
        case .text:
            openTextPreviewer(model: model)
        case .teamContent:
            openContentPreviewer(model: model)
        default:
            break
        }
    }

    func messageCellQuoteDidTapped(cell: ChatMessageBaseCell) {
        guard let quoteModel = cell.cellModel?.quoteModel else {
            return
        }
        if quoteModel.deletedAt > 0 {
            // The quoted message has been deleted.
            ChatILog("messageCellQuoteDidTapped: \(quoteModel.messageID) type: \(quoteModel.messageType) already deleted")
            return
        }
        ChatILog("messageCellQuoteDidTapped: \(quoteModel.messageID) type: \(quoteModel.messageType)")
        switch quoteModel.messageType.semanticType {
        case .text:
            openTextPreviewer(model: quoteModel)
        case .contact:
            if let contactModel = quoteModel as? MessageContactModel,
               let publicKey = contactModel.contactPubkey {
                ContactServiceInstance()?.pushContactProfile(with: publicKey.hex)
            }
        case .groupCard:
            if let groupCardModel = quoteModel as? MessageGroupCardModel {
                enterGroupRequest(groupCardModel: groupCardModel)
            }
        case .channelCard:
            if let channelCardModel = quoteModel as? MessageChannelCardModel {
                enterChannelApplyRequest(channelCardModel: channelCardModel)
            }
        case .image, .video:
            openPhotoBrowser(cell: cell, model: quoteModel)
        case .voice:
            if let voiceModel = quoteModel as? MessageVoiceModel {
                playVoice(with: voiceModel)
            }
        case .dmCall:
            if let callModel = quoteModel as? MessagePrivateCallModel {
                beginCall(isVideo: callModel.isVideo)
            }
        case .file:
            fileCellDidTapped(model: quoteModel)
        default:
            break
        }
    }

    func messageCellDidRetry(cell: ChatMessageBaseCell) {
        guard let cellModel = cell.cellModel else {
            return
        }
        ChatILog("messageCellDidRetry: \(cellModel.messageID) type: \(cellModel.messageType)")
        showRetryAlert(model: cellModel)
    }

    func messageMenu(model: MessageModel, shouldShow type: MessageMenuType) -> Bool {
        return shouldShowMessageMenuItem(type, model: model)
    }

    func messageMenu(model: MessageModel, didSelect type: MessageMenuType) {
        ChatILog("messageMenu didSelect: \(model.messageID) type: \(type)")
        guard canHandleMessageMenuItem(type, model: model) else {
            return
        }
        switch type {
        case .forward:
            handleForwardMessage(model: model)
        case .recall:
            handleRecallMessage(model: model)
        case .delete:
            handleDeleteMessage(model: model)
        case .quote:
            handleQuoteMessage(model: model)
        case .block:
            handleBlockMessage(model: model)
        case .speaker, .earpiece:
            handleVoicePlayback()
        case .silentPlay:
            handleVideoSilentPlay(model: model)
        default:
            break
        }
    }

    func barMessageDidExpired(messageID: String) {
        manager?.msgOperator.delete(id: messageID)
    }

    func barMessageCountDownDidEnd(messageID: String) {
        manager?.msgOperator.delete(id: messageID)
        // If a message deleted by a countdown ending drops the message count below the load-more limit, automatically load more messages
        // to avoid blank space in the message list.
        if isMessagesNumberLessThanLimit() {
            manager?.fetcher.loadmore()
        }
    }

    func messageViewDidReedit(model: MessageRecallModel) {
        chatBar.reedit(model: model)
    }
}

extension ChatMessageBaseViewController {
    public func endMessageEditing() {
        messageView.dismissMenuView()
        chatBar.cancelFirstResponder()
    }

    private func showRetryAlert(model: MessageModel) {
        performBeforeSending { [weak self] in
            MSAlert.showAlert(
                title: "chat_resend_popup_desc".localized,
                rightActionTitle: "chat_resend_popup_button".localized,
                rightHandler: { [weak self] in
                    MSAlert.dismissAlert()
                    self?.manager?.msgOperator.retry(id: model.messageID)
                })
        }
    }

    private func enterGroupRequest(groupCardModel: MessageGroupCardModel) {
        guard let groupId = groupCardModel.groupId else {
            return
        }
//        guard groupId != chatEntity?.id else {
//            ChatILog("enterGroupRequest: cannot enter current chat group")
//            return
//        }
        guard GroupMemberOpr.shared.findSelf(groupId: groupId) == nil else {
            ChatILog("enterGroupRequest: already in this group")
            // current user already in this group
            let config = PushMessageConfiguration(chatId: groupId)
            ChatServiceInstance()?.pushChatMessage(config: config)
            return
        }
        ChatILog("enterGroupRequest: push group apply \(groupId)")
        let config = PushGroupApplyConfiguration(
            groupId: groupId,
            groupName: groupCardModel.groupName,
            avatarURL: groupCardModel.groupAvatarURL,
            createdAt: groupCardModel.card?.createdAt ?? 0,
            sharePubkey: groupCardModel.card?.sharedPubkey,
            sig: groupCardModel.card?.sig,
            version: groupCardModel.card?.version
        )
        ChatServiceInstance()?.pushGroupApply(config: config)
    }

    private func enterChannelApplyRequest(channelCardModel: MessageChannelCardModel) {
        let channelId = channelCardModel.channelId
        guard channelId.isEmpty == false else {
            return
        }

        ChatServiceInstance()?.pushChannelApplyOrMessage(
            channelId: channelId,
            onSuccess: nil,
            onFailure: nil
        )
    }

    /// Checks whether the number of loaded messages is below the load-more limit.
    private func isMessagesNumberLessThanLimit() -> Bool {
        let count = manager?.data.count ?? 0
        let limit = ChatMsgFetcher.LoadMoreMessageLimit
        return count < limit
    }
}
