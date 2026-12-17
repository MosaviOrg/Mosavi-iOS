//
//  ChatForwardViewController+Action.swift
//  MOSS
//

import MossClientUI

extension ChatForwardViewController {

    @objc func closeButtonAction() {
        dismissForward()
    }

    func showSendView() {
        guard let data = manager?.sharedData else {
            return
        }
        let selectedChat = multiSelectorView.selectedModels.compactMap { item in
            if let model = item as? ForwardChatModel {
                return model
            }
            let model = ForwardChatModel(chatId: item.bottomChatId)
            return model
        }
        let configData = ChatForwardSendView.ConfigData(
            selectedChat: selectedChat,
            sharedData: data
        )
        let sendView = ChatForwardSendView(with: configData)
        sendView.delegate = self
        if let navigationBar = self.navigationController?.view {
            sendView.showInView(view: navigationBar)
        } else {
            sendView.showInView(view: view)
        }
    }

    func dismissForward(isSent: Bool = false) {
        navigationController?.dismiss(animated: true) {
            if isSent {
                MSAlert.showToast(title: "universal_sent_toast".localized)
            }
        }
    }

    func enterSearchPage() {
        let config = SearchChatPageConfiguration(
            prepareChatSelect: { [weak self] chatId in
                guard let self else { return false }
                return multiSelectorView.selectedModels.contains { $0.bottomChatId == chatId }
            },
            checkChatSelect: { [weak self] chatId in
                guard let self else { return true }
                return checkSelectChat(chatId: chatId)
            },
            completeChatSelect: { [weak self] chatId in
                self?.didSelectChat(chatId: chatId)
            }
        )
        searchServiceResult = SearchServiceInstance()?.pushSearchChatPage(config: config)
    }

    func enterContactList() {
        let config = PresentContactListConfiguration(
            enterFrom: .forward,
            prepareContactSelect: { [weak self] pubkey in
                guard let self else { return false }
                return multiSelectorView.selectedModels.contains { $0.bottomChatId == pubkey }
            },
            checkContactSelect: { [weak self] pubkey in
                guard let self else { return true }
                return checkSelectChat(chatId: pubkey)
            },
            completeContactSelect: { [weak self] pubkey in
                self?.didSelectChat(chatId: pubkey)
            }
        )
        contactServiceResult = ContactServiceInstance()?.presentContactList(config: config)
    }

    func enterGroupList() {
        let config = PresentGroupListConfiguration(
            enterFrom: .forward,
            prepareGroupSelect: { [weak self] groupId in
                guard let self else { return false }
                return multiSelectorView.selectedModels.contains { $0.bottomChatId == groupId }
            },
            checkGroupSelect: { [weak self] groupId in
                guard let self else { return false }
                return checkSelectChat(chatId: groupId)
            },
            completeGroupSelect: { [weak self] groupId in
                self?.didSelectChat(chatId: groupId)
            }
        )
        contactServiceResult = ContactServiceInstance()?.presentGroupList(config: config)
    }

    func enterChannelList() {
        let config = PresentChannelListConfiguration(
            enterFrom: .forward,
            prepareChannelSelect: { [weak self] channelId in
                guard let self else { return false }
                return multiSelectorView.selectedModels.contains { $0.bottomChatId == channelId }
            },
            checkChannelSelect: { [weak self] channelId in
                guard let self else { return false }
                return checkSelectChat(chatId: channelId)
            },
            completeChannelSelect: { [weak self] channelId in
                self?.didSelectChat(chatId: channelId)
            }
        )
        channelServiceResult = ContactServiceInstance()?.presentChannelList(config: config)
    }

    func checkMultiSelectNumber() -> Bool {
        let limit = AppSettings.Chat.maxNumberOfSharedChats
        guard multiSelectorView.selectedModels.count < limit else {
            let title = String(format: "se_recipient_limit_alert_ios".localized, "\(limit)")
            MSAlert.showSingleAlert(title: title)
            return false
        }
        return true
    }

    private func checkSelectChat(chatId: String) -> Bool {
        let selectChat = multiSelectorView.selectedModels.first { item in
            return item.bottomChatId == chatId
        }
        if selectChat != nil {
            // selectChat exists, means already selected
            return true
        }
        guard let model = ForwardChatModel(chatId: chatId), model.isEnabled else {
            return false
        }
        return checkMultiSelectNumber()
    }

    private func didSelectChat(chatId: String) {
        guard let model = ForwardChatModel(chatId: chatId) else {
            return
        }
        guard model.isEnabled else {
            return
        }
        toggleSelectedModel(model)
    }

    private func toggleSelectedModel(_ model: ForwardChatModel) {
        let contactExist = multiSelectorView.selectedModels.contains { item in
            return item.bottomChatId == model.chatId
        }
        if contactExist {
            tableView.changeMemberState(pubkey: model.chatId, isSelected: false)
            multiSelectorView.removeModel(model: model)
        } else {
            tableView.changeMemberState(pubkey: model.chatId, isSelected: true)
            multiSelectorView.addModel(model: model)
        }
    }
}
