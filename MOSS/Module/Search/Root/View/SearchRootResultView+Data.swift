//
//  SearchRootResultView+Data.swift
//  MOSS
//

import MossKit
import MossNostrKit

extension SearchRootResultView {

    public func updateResult(
        contacts: [SearchUserModel],
        groups: [SearchGroupModel],
        channels: [SearchChannelModel] = [],
        unjoinedChannels: [SearchChannelModel] = [],
        chatMsgs: [SearchBaseModel] = []
    ) {
        contactModels = contacts
        groupModels = groups
        channelModels = channels
        unjoinedChannelModels = unjoinedChannels
        chatMsgModels = chatMsgs
    }

    public func reloadData() {
        buildCellData()
        tableView.reloadData()
    }

    private func buildCellData() {
        var result: [SearchResultCellType] = []
        defer {
            self.data = result
        }

        guard let searchText, !isEmptyString(searchText) else {
            return
        }

        /// Check whether it is a pubkey
        let pubkey = try? NostrUtils.parseToPubkey(searchText)

        // If there is no data at all
        if contactModels.isEmpty &&
            groupModels.isEmpty &&
            channelModels.isEmpty &&
            unjoinedChannelModels.isEmpty &&
            chatMsgModels.isEmpty {
            if pubkey != nil, viewType == .normal {
                result.append(.pubkey)
            } else {
                result.append(.empty)
            }
            return
        }

        // Add contacts
        addContactModels(to: &result)
        numberOfModelBeforeGroup = result.count

        // Add groups
        addGroupModels(to: &result)
        numberOfModelBeforeChannel = result.count

        // Add channels
        addChannelModels(to: &result)
        numberOfModelBeforeUnjoinedChannel = result.count

        // Add unjoined channels
        addUnjoinedChannelModels(to: &result)
        numberOfModelBeforeChat = result.count

        // Add chat messages
        addChatModels(to: &result)

        // If there is a pubkey, append a pubkey node
        if pubkey != nil, viewType == .normal {
            result.append(contentsOf: [.block, .pubkey])
        }
    }

    private func addContactModels(to result: inout [SearchResultCellType]) {
        guard !contactModels.isEmpty else { return }
        result.append(.block)
        result.append(.contactTitle)
        let itemType: SearchResultCellType
        switch viewType {
        case .normal:
            itemType = .contact
        case .multiSelect:
            itemType = .multiContact
        }
        addModels(contactModels, to: &result, itemType: itemType, moreType: .contactMore)
    }

    private func addGroupModels(to result: inout [SearchResultCellType]) {
        guard !groupModels.isEmpty else { return }
        result.append(.block)
        result.append(.groupTitle)
        let itemType: SearchResultCellType
        switch viewType {
        case .normal:
            itemType = .group
        case .multiSelect:
            itemType = .multiGroup
        }
        addModels(groupModels, to: &result, itemType: itemType, moreType: .groupMore)
    }

    private func addChannelModels(to result: inout [SearchResultCellType]) {
        guard !channelModels.isEmpty else { return }
        result.append(.block)
        result.append(.channelJoinedTitle)
        let itemType: SearchResultCellType
        switch viewType {
        case .normal:
            itemType = .channel
        case .multiSelect:
            itemType = .multiChannel
        }
        addModels(channelModels, to: &result, itemType: itemType, moreType: .channelJoinedMore)
    }

    private func addUnjoinedChannelModels(to result: inout [SearchResultCellType]) {
        guard !unjoinedChannelModels.isEmpty else { return }
        result.append(.block)
        result.append(.channelUnjoinedTitle)
        addModels(
            unjoinedChannelModels,
            to: &result,
            itemType: .channelUnjoined,
            moreType: .channelUnjoinedMore
        )
    }

    private func addChatModels(to result: inout [SearchResultCellType]) {
        guard !chatMsgModels.isEmpty else { return }
        result.append(.block)
        result.append(.chatTitle)

        for model in chatMsgModels.prefix(3) {
            if model is SearchChatModel {
                result.append(.chat)
            } else if model is SearchMessageModel {
                result.append(.message)
            }
        }
        if chatMsgModels.count > 3 {
            result.append(.chatMore)
        }
    }

    private func addModels<T>(
        _ models: [T],
        to result: inout [SearchResultCellType],
        itemType: SearchResultCellType,
        moreType: SearchResultCellType,
        maxCount: Int = 3
    ) {
        result.append(contentsOf: models.prefix(maxCount).map { _ in itemType })
        if models.count > maxCount {
            result.append(moreType)
        }
    }

}
