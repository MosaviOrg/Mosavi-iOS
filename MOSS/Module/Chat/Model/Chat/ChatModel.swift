//
//  ChatModel.swift
//  MOSS
//

import MossClientDB
import MossClientRelay
import MossKit
import MossNostrKit

protocol ChatModelDelegate: AnyObject {
    func modelDidUpdate(model: ChatModel)
}

class ChatModel {
    enum LastMsgType {
        case none
        case draft(text: String)
        case mention
        case notice
        case joinRequest
    }

    weak var delegate: ChatModelDelegate?

    /// current user keyPair
    var keyPair: KeyPair? { AccountServiceInstance()?.keyPair }
    var pubkey: String? { keyPair?.publicKeyHex }

    // From chat DB
    let chatID: String
    let chatType: ChatType
    let createdAt: Int64
    /// Time the chat history was cleared; unread messages must be later than this
    var deletedMsgAt: Int64 = 0
    var lastReadedAt: Int64 = 0
    /// Unread count synced from the channel server; used as a fallback until local messages finish syncing.
    var channelUnreadCount: Int = 0
    var isMute: Bool = false
    var isHidden: Bool = false
    var isSticky: Bool = false
    var barTTL: Int?
    var draftText: String?
    var draftUpdateAt: Int64?

    // From user or group DB
    var name: String?
    var nameColor: UIColor?
    var avatarUrl: URL?
    /// Time of the last kind 0 request
    var lastFetchAt: Int?

    // From message DB
    var lastMessage: MessageEntity?
    /// ID of the last valid message, used to verify that the lightweight summary matches the full message cache.
    var lastMessageID: String?
    /// Time of the last valid message, used for list sorting and time display.
    var lastMessageAt: Int64 = 0
    var lastUserName: String?
    /// Unread message count computed from the local Message table.
    var messageUnreadCount: Int = 0
    /// State shown ahead of the last message, such as a draft or reminder.
    var lastMsgType: LastMsgType = .none
    /// Whether full message data such as lastMessage, lastUserName and lastMsgType has been loaded.
    /// When false, only the data needed for list sorting and unread count is available; the full message must be loaded before the cell is displayed.
    var isLastMsgLoaded = false
    var isSectionLast: Bool = false

    required init(entity: ChatEntity) {
        chatID = entity.id
        chatType = entity.type
        createdAt = entity.createdAt

        updateChatInfo(entity: entity)
        updateBaseInfo()
        updateDraftInfo(chatEntity: entity)
    }

    // MARK: - Update

    public func updateModel() {
        guard let chatEntity = ChatOpr.shared.find(id: chatID) else {
            return
        }
        updateChatInfo(entity: chatEntity)
        updateBaseInfo()
        updateDraftInfo(chatEntity: chatEntity)
        updateLastMsg()
        notifyDidUpdate()
    }

    public func updateBaseInfo() {
        switch chatType {
        case .dm:
            updateUserInfo()
        case .group:
            updateGroupInfo()
        case .channel:
            updateChannelInfo()
        case .team:
            updateTeamInfo()
        }
    }

    private func updateChatInfo(entity: ChatEntity) {
        deletedMsgAt = entity.deletedMsgAt
        lastReadedAt = entity.lastReadedAt
        channelUnreadCount = entity.unreadCount
        isMute = entity.isMute
        isHidden = entity.isHide
        isSticky = entity.isSticky
        barTTL = entity.metadata?.barTTL
    }

    private func updateUserInfo() {
        if let userEntity = UserMetadataOpr.shared.find(pubkey: chatID) {
            name = userEntity.aliasUserName
            avatarUrl = userEntity.pictureURL
            lastFetchAt = userEntity.lastFetchAt
        } else {
            name = NostrUtils.shortenPubkey(chatID)
        }
        // Try to fetch user info on every render
        metadataFetchQueue.add(pubkey: chatID, lastFetchAt: lastFetchAt)
    }

    private func updateGroupInfo() {
        if let groupEntity = GroupMetadataOpr.shared.find(id: chatID) {
            name = groupEntity.groupName
            avatarUrl = groupEntity.avatarURL
        } else {
            name = chatID
        }
    }

    private func updateChannelInfo() {
        if let channelEntity = ChannelMetadataOpr.shared.find(id: chatID) {
            // Channel name display priority: remark > name
            name = channelEntity.channelName
            avatarUrl = channelEntity.avatarURL
        } else {
            name = chatID
        }
    }

    private func updateTeamInfo() {
        let lng = SettingsServiceInstance.appLanguage
        let teamEntity = ServerMetadataOpr.shared.find(id: chatID, lang: lng)
        name = teamEntity?.name ?? "official_team_name".localized
        avatarUrl = teamEntity?.avatarURL
        if let nameColor = teamEntity?.nameColor {
            self.nameColor = UIColor.color(hexString: nameColor)
        }
    }

    private func updateDraftInfo(chatEntity: ChatEntity) {
        // DMs, groups and channels have editor drafts; team accounts and official accounts do not need draft parsing.
        guard chatType == .dm || chatType == .group || chatType == .channel else {
            return
        }

        let nextDraftUpdateAt = chatEntity.draftUpdateAt

        // Sync draftUpdateAt when the draft is cleared, so the draft can be parsed again when it is written later.
        guard let draftData = chatEntity.draftData else {
            draftText = nil
            draftUpdateAt = nextDraftUpdateAt
            return
        }

        // draftUpdateAt acts as a lightweight version for draftData; reuse the existing preview when unchanged to avoid re-parsing very long drafts.
        if nextDraftUpdateAt != nil,
           draftUpdateAt == nextDraftUpdateAt {
            return
        }

        let attributedTextRepresentation = try? JSONDecoder().decode(DraftTextRepresentation.self, from: draftData)
        draftText = attributedTextRepresentation?.toPreviewString()
        draftUpdateAt = nextDraftUpdateAt
    }

    // MARK: - Delegate

    func notifyDidUpdate() {
        DispatchQueue.asyncMain { [weak self] in
            guard let self else { return }
            delegate?.modelDidUpdate(model: self)
        }
    }
}
