//
//  ChatForwardViewController+Delegate.swift
//  MOSS
//

import Foundation
import MossKit

extension ChatForwardViewController: ChatForwardManagerDelegate {
    func didFinishRefreshChatList() {
        tableView.reloadData()
    }
}

extension ChatForwardViewController: ChatForwardTableViewDelegate {
    func didSelectedSearch() {
        enterSearchPage()
    }

    func didSelectedContact() {
        enterContactList()
    }

    func didSelectedGroup() {
        enterGroupList()
    }

    func didSelectedChannel() {
        enterChannelList()
    }

    func checkCouldSelectChat(model: ForwardChatModel) -> Bool {
        guard model.isEnabled else {
            return false
        }
        if model.state == .select {
            // Always allow to disselect a chat
            return true
        }
        return checkMultiSelectNumber()
    }

    func didSelectedChat(model: ForwardChatModel) {
        multiSelectorView.addModel(model: model)
    }

    func didUnselectedChat(model: ForwardChatModel) {
        multiSelectorView.removeModel(model: model)
    }
}

extension ChatForwardViewController: ChatSelectBottomViewDelegate {
    func didUnselectedMember(model: ChatSelectBottomItem) {
        tableView.changeMemberState(pubkey: model.bottomChatId, isSelected: false)
        searchServiceResult?.updateSearch()
        contactServiceResult?.refreshContact()
        channelServiceResult?.refreshContact()
    }

    func didClickedDoneButton() {
        showSendView()
    }
}

extension ChatForwardViewController: ChatForwardSendViewDelegate {
    func sendAction(chatModels: [ForwardChatModel], inputText: String?) {
        manager?.sendMsg(chatModels: chatModels, text: inputText)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) { [weak self] in
            self?.dismissForward(isSent: true)
        }
    }
}
