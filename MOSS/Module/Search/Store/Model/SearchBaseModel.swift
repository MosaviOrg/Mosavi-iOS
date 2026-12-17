//
//  SearchBaseModel.swift
//  MOSS
//

import MossClientNet
import MossClientDB
import MossKit

let SEARCH_TITLE_FONT = UIFont.pingFangSemibold(ofSize: .titleMedium)
let SEARCH_DESC_FONT = UIFont.pingFangRegular(ofSize: .bodyMedium)

class SearchBaseModel {
    enum DisableReason: Equatable {
        /// The current user is invisible in the channel and forwarding a message would expose their identity, so selection is disabled.
        case currentUserAnonymousInChannel
        /// The channel has muted all members, so the current conversation cannot be a forwarding target.
        case channelAllMuted
    }

    let searchText: String
    let chatID: String
    let chatType: ChatType

    var chatName: String?
    var avatarURL: URL?
    var disableReason: DisableReason?
    var isDisabled: Bool {
        return disableReason != nil
    }

    required init(searchText: String, chatID: String, chatType: ChatType) {
        self.searchText = searchText
        self.chatID = chatID
        self.chatType = chatType
    }

    func updateMetadata(with metadata: SearchMetadataProtocol?) {
        self.chatName = metadata?.searchName
        self.avatarURL = metadata?.searchAvatarURL
        self.disableReason = resolveDisableReason()
    }

    func calculateSearchTextRange() {}

    func resolveDisableReason() -> DisableReason? {
        return nil
    }

    func nonEmptyDescText(_ text: String?) -> String? {
        guard let text = text?.trimmed, !text.isEmpty else {
            return nil
        }
        return text
    }

    func isEqualTo(model: SearchBaseModel) -> Bool {
        if type(of: self) != type(of: model) {
            return false
        }
        return chatID == model.chatID
    }
}

extension SearchBaseModel: Equatable {
    static func == (lhs: SearchBaseModel, rhs: SearchBaseModel) -> Bool {
        return lhs.isEqualTo(model: rhs)
    }
}
