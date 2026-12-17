//
//  ChatMemberModel.swift
//  MOSS
//

import MossClientNet
import MossClientDB
import MossClientRelay
import Foundation
import MossNostrKit

/// Generic member selection model, used for contact / candidate user scenarios.
/// For members inside a group/channel, use `GroupChatMemberModel` / `ChannelChatMemberModel`.
class ChatMemberModel {
    enum State {
        /// Disabled state, keeping the legacy display: grayed out with the selected mark shown.
        case disable
        /// Disabled state, but with the unselected mark shown; used for candidates that cannot be selected twice, such as adding members.
        case disabledUnselected
        case unselect
        case select
    }

    let pubkey: String
    let _chatId: String?
    let _chatType: ChatType
    var userName: String {
        if let userAliasName, userAliasName.count > 0 {
            return userAliasName
        } else if let memberAliasName, memberAliasName.count > 0 {
            return memberAliasName
        } else if let name {
            return name
        }
        return NostrUtils.shortenPubkey(pubkey)
    }

    /// Title for regular contact candidates: shows the original profile name, to avoid using the current account's remark as the main title.
    var contactTitleText: String {
        guard let name = name?.trimmed, !name.isEmpty else {
            return NostrUtils.shortenPubkey(pubkey)
        }
        return name
    }

    /// Description for regular contact candidates: shows the remark name the current account set for this user.
    var contactAliasText: String? {
        guard let userAliasName = userAliasName?.trimmed,
              !userAliasName.isEmpty else {
            return nil
        }
        return String(format: "universal_label_value_format".localized, "universal_alias".localized, userAliasName)
    }

    /// Latinized username field, available only when contact data is present
    private(set) var contactNameLatin: String?
    /// User profile nickname
    private(set) var name: String?
    /// Remark name the current account set for this user
    private(set) var userAliasName: String?
    /// Member's nickname within the current conversation; the lookup strategy is implemented by subclasses.
    private(set) var memberAliasName: String?
    private(set) var avatarURL: URL?
    var state: State = .unselect
    var isDisabled: Bool {
        switch state {
        case .disable, .disabledUnselected:
            return true
        case .unselect, .select:
            return false
        }
    }

    /// Generic initializer: builds the member model from the user public key and conversation ID
    /// - Parameters:
    ///  - pubkey: user public key
    ///  - chatId: conversation ID, optional (may be nil when there is no conversation context, e.g. during creation)
    ///  - chatType: conversation type
    init(
        pubkey: String,
        chatId: String? = nil,
        chatType: ChatType
    ) {
        self.pubkey = pubkey
        self._chatId = chatId
        self._chatType = chatType
        if pubkey == AccountServiceInstance()?.loginPubkey {
            state = .disable
        }
        updateModel()
    }

    /// Builds the member model from a contact entity.
    /// - Parameters:
    ///   - contactEntity: contact entity
    ///   - chatId: conversation ID associated with the current business flow; only needed for scenarios such as adding members to a group/channel
    ///   - chatType: conversation type associated with the current business flow; pure contact scenarios can keep the default `.dm`
    convenience init(
        contactEntity: ContactEntity,
        chatId: String? = nil,
        chatType: ChatType = .dm
    ) {
        self.init(pubkey: contactEntity.pubkey, chatId: chatId, chatType: chatType)
        self.contactNameLatin = contactEntity.nameLatin
    }

    /// Refreshes the model's display data (avatar, nickname, remark, in-conversation nickname)
    func updateModel() {
        let userEntity = UserMetadataOpr.shared.find(pubkey: pubkey)
        avatarURL = resolveAvatarURL(userEntity: userEntity)
        name = userEntity?.userName
        userAliasName = userEntity?.userAlias
        memberAliasName = resolveMemberAliasName()
        enqueueMetadataFetch(userEntity: userEntity)
    }

    /// Subclasses may override: avatar source strategy
    func resolveAvatarURL(userEntity: UserMetadataEntity?) -> URL? {
        return userEntity?.pictureURL
    }

    /// Subclasses may override: in-conversation nickname source strategy
    func resolveMemberAliasName() -> String? {
        return nil
    }

    /// Subclasses may override: metadata fetch queue strategy
    func enqueueMetadataFetch(userEntity: UserMetadataEntity?) {
        metadataFetchQueue.add(pubkey: pubkey, lastFetchAt: userEntity?.lastFetchAt)
    }

    func toggleState() {
        guard !isDisabled else {
            return
        }
        switch state {
        case .disable, .disabledUnselected:
            return
        case .unselect:
            state = .select
        case .select:
            state = .unselect
        }
    }
}

extension ChatMemberModel: ChatSelectBottomItem {
    var bottomChatId: String { pubkey }
    var bottomChatType: ChatType { .dm }
    var bottomDisplayName: String { userName }
    var bottomAvatarURL: URL? { avatarURL }
}

extension ChatMemberModel: Equatable {
    static func == (lhs: ChatMemberModel, rhs: ChatMemberModel) -> Bool {
        return lhs.pubkey == rhs.pubkey
    }
}
