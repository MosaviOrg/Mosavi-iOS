//
//  ForwardChatModel.swift
//  MOSS
//

import MossClientNet
import MossClientDB
import MossNostrKit

class ForwardChatModel {
    enum State {
        case unselect
        case select
    }

    enum DisableReason: Equatable {
        /// The current user is in stealth mode in the channel, and forwarding would reveal their identity, so selection is disabled.
        case currentUserAnonymousInChannel
        /// The channel has mute-all enabled, so this conversation cannot be a forward target.
        case channelAllMuted
    }

    var state: State = .unselect
    private(set) var disableReason: DisableReason?
    var avatarURL: URL?
    private(set) var name: String?
    private(set) var aliasName: String?
    /// Member count of the group or channel, used for the name display in the forward list.
    private(set) var memberCount: Int?
    private(set) var barTTL: Int?

    var displayName: String {
        var _name = NostrUtils.shortenPubkey(chatId)
        if let aliasName, aliasName.count > 0 {
            _name = aliasName
        } else if let name {
            _name = name
        }
        if let memberCount {
            _name = String(format: "universal_title_count_format".localized, _name, String(memberCount))
        }
        return _name
    }

    let chatId: String
    let chatType: ChatType

    var isEnabled: Bool {
        return disableReason == nil
    }

    init(chatModel: ChatModel) {
        chatId = chatModel.chatID
        chatType = chatModel.chatType
        avatarURL = chatModel.avatarUrl
        name = chatModel.name
        switch chatModel.chatType {
        case .group:
            memberCount = GroupMemberOpr.shared.countMembers(for: chatId)
        case .channel:
            memberCount = ChannelMetadataOpr.shared.find(id: chatId)?.memberCount
        case .dm, .team:
            break
        }
        barTTL = chatModel.barTTL
        disableReason = resolveDisableReason()
    }

    convenience init?(chatId: String) {
        if let chatEntity = ChatOpr.shared.find(id: chatId) {
            let chatModel = ChatModel(entity: chatEntity)
            self.init(chatModel: chatModel)
        } else {
            return nil
        }
    }

    func updateMetadata(with metadata: UserMetadataEntity?) {
        guard let userEntity = metadata else {
            return
        }
        self.avatarURL = userEntity.pictureURL
        self.name = userEntity.name
        self.aliasName = userEntity.alias
    }

    func toggleState() {
        guard isEnabled else {
            return
        }
        switch state {
        case .unselect:
            state = .select
        case .select:
            state = .unselect
        }
    }

    func refreshDisableReason() {
        disableReason = resolveDisableReason()
    }

    private func resolveDisableReason() -> DisableReason? {
        guard chatType == .channel else {
            return nil
        }
        if ChannelMetadataOpr.shared.find(id: chatId)?.isAllMutedForSelf == true {
            return .channelAllMuted
        }
        if ChannelMemberOpr.shared.findSelf(channelId: chatId)?.isHidden == true {
            return .currentUserAnonymousInChannel
        }
        return nil
    }
}

extension ForwardChatModel: ChatSelectBottomItem {
    var bottomChatId: String { chatId }
    var bottomChatType: ChatType { chatType }
    var bottomDisplayName: String { displayName }
    var bottomAvatarURL: URL? { avatarURL }
}

extension ForwardChatModel: Equatable {
    static func == (lhs: ForwardChatModel, rhs: ForwardChatModel) -> Bool {
        return lhs.chatId == rhs.chatId
    }
}
