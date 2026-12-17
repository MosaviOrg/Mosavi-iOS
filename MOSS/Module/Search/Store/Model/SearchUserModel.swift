//
//  SearchUserModel.swift
//  MOSS
//

import MossClientDB
import Foundation
import MossNostrKit

/// User-type search results, covering contacts, blocked users, group members, channel members and service accounts.
/// For groups and channels themselves, use `SearchGroupModel` / `SearchChannelModel` respectively.
class SearchUserModel: SearchBaseModel {

    let groupId: String?

    /// Contact / group member / channel member search results always map to a DM user.
    init(
        searchText: String,
        chatID: String,
        inGroup groupId: String? = nil
    ) {
        self.groupId = groupId
        super.init(searchText: searchText, chatID: chatID, chatType: .dm)
    }

    /// Compatible with the `SearchBaseModel` required init; non-DM user-type results such as service accounts / team accounts go through here.
    required init(searchText: String, chatID: String, chatType: ChatType) {
        self.groupId = nil
        super.init(searchText: searchText, chatID: chatID, chatType: chatType)
    }

    // MARK: - Public

    /// Nickname I set for the user
    var userAlias: String?
    /// User bio
    var userAbout: String?
    /// Group nickname set by the user
    var userGroupAlias: String?
    /// Role returned / queried locally in the group member search scenario; only has a value in that scenario.
    var groupMemberRole: GroupMemberRole?
    /// Channel nickname set by the user
    var userChannelAlias: String?
    /// Role returned by the channel member search API; only has a value in the remote channel member search scenario.
    var channelMemberRole: ChannelMemberRole?
    /// Invisible status returned by the channel member search API; only has a value in the remote channel member search scenario.
    var channelMemberIsHidden = false
    /// Color of the non-highlighted part of the search result name
    var defaultTitleColor = UIColor.textColorPrimary

    var titleAttributeText: NSAttributedString? {
        guard let chatName else {
            return nil
        }
        var attrs: [NSAttributedString.Key: Any] = [:]
        attrs[.font] = SEARCH_TITLE_FONT
        attrs[.foregroundColor] = defaultTitleColor
        let result = NSMutableAttributedString(string: chatName, attributes: attrs)
        if let nameSearchRange {
            result.addAttribute(.foregroundColor, value: UIColor.error6, range: nameSearchRange)
        }

        return result.copy() as? NSAttributedString
    }

    var descText: String? {
        if let userAlias = nonEmptyDescText(userAlias) {
            return String(format: "universal_label_value_format".localized, "universal_alias".localized, userAlias)
        }
        if let userAbout = nonEmptyDescText(userAbout) {
            return String(format: "universal_label_value_format".localized, "universal_user_description".localized, userAbout)
        }
        if let userGroupAlias = nonEmptyDescText(userGroupAlias) {
            return String(format: "universal_label_value_format".localized, "universal_group_alias".localized, userGroupAlias)
        }
        if let userChannelAlias = nonEmptyDescText(userChannelAlias) {
            return String(format: "universal_label_value_format".localized, "universal_channel_alias".localized, userChannelAlias)
        }
        return nil
    }

    var descAttributeText: NSAttributedString? {
        var attrs: [NSAttributedString.Key: Any] = [:]
        attrs[.font] = SEARCH_DESC_FONT
        attrs[.foregroundColor] = UIColor.textColorPrimary
        if let userAlias = nonEmptyDescText(userAlias), let aliasSearchRange {
            let attrText = NSMutableAttributedString(string: userAlias, attributes: attrs)
            attrText.addAttribute(.foregroundColor, value: UIColor.error6, range: aliasSearchRange)
            let result = NSMutableAttributedString(string: "universal_alias".localized + "universal_label_separator".localized, attributes: attrs)
            result.append(attrText)
            return result.copy() as? NSAttributedString
        }
        if let userGroupAlias = nonEmptyDescText(userGroupAlias), let groupAliasSearchRange {
            let attrText = NSMutableAttributedString(string: userGroupAlias, attributes: attrs)
            attrText.addAttribute(.foregroundColor, value: UIColor.error6, range: groupAliasSearchRange)
            let result = NSMutableAttributedString(string: "universal_group_alias".localized + "universal_label_separator".localized, attributes: attrs)
            result.append(attrText)
            return result.copy() as? NSAttributedString
        }
        if let userChannelAlias = nonEmptyDescText(userChannelAlias), let channelAliasSearchRange {
            let attrText = NSMutableAttributedString(string: userChannelAlias, attributes: attrs)
            attrText.addAttribute(.foregroundColor, value: UIColor.error6, range: channelAliasSearchRange)
            let result = NSMutableAttributedString(string: "universal_alias".localized + "universal_label_separator".localized, attributes: attrs)
            result.append(attrText)
            return result.copy() as? NSAttributedString
        }
        if let userAbout = nonEmptyDescText(userAbout), let aboutSearchRange {
            let attrText = NSMutableAttributedString(string: userAbout, attributes: attrs)
            attrText.addAttribute(.foregroundColor, value: UIColor.error6, range: aboutSearchRange)
            let result = NSMutableAttributedString(string: "universal_user_description".localized + "universal_label_separator".localized, attributes: attrs)
            result.append(attrText)
            return result.copy() as? NSAttributedString
        }
        return nil
    }

    // MARK: - Override

    override func updateMetadata(with metadata: SearchMetadataProtocol?) {
        super.updateMetadata(with: metadata)
        channelMemberIsHidden = false
        if let userEntity = metadata as? UserMetadataEntity {
            let pubkeyName = NostrUtils.shortenPubkey(userEntity.pubkey)
            self.chatName = (userEntity.displayName ?? userEntity.name) ?? pubkeyName
            self.userAlias = userEntity.alias
            self.userAbout = userEntity.about?.trimmed
            // The group member search scenario may include a group nickname and group role.
            if let groupId {
                let groupMemberEntity = GroupMemberOpr.shared.find(groupId: groupId, pubkey: userEntity.pubkey)
                self.userGroupAlias = groupMemberEntity?.alias
                self.groupMemberRole = groupMemberEntity?.role
            }
        } else if let serverMetadata = metadata as? ServerMetadataEntity {
            if let nameColor = serverMetadata.nameColor {
                self.defaultTitleColor = UIColor.color(hexString: nameColor)
            }
        } else if let channelMemberItem = metadata as? SearchChannelMemberItem {
            self.userChannelAlias = channelMemberItem.alias
            self.channelMemberRole = ChannelMemberRole.from(string: channelMemberItem.role.rawValue)
            self.channelMemberIsHidden = channelMemberItem.isHidden
            self.nameSearchRange = channelMemberItem.nameSearchRange
            self.channelAliasSearchRange = channelMemberItem.aliasSearchRange
        } else if let channelBlacklistItem = metadata as? SearchChannelBlacklistItem {
            self.nameSearchRange = channelBlacklistItem.nameSearchRange
        }
    }

    private var nameSearchRange: NSRange?
    private var aliasSearchRange: NSRange?
    private var aboutSearchRange: NSRange?
    private var groupAliasSearchRange: NSRange?
    private var channelAliasSearchRange: NSRange?
    override func calculateSearchTextRange() {
        let _searchText = searchText.lowercased()
        if let chatName {
            if let range = chatName.lowercased().range(of: _searchText) {
                nameSearchRange = NSRange(range, in: chatName)
            }
        }
        if let userAlias {
            if let range = userAlias.lowercased().range(of: _searchText) {
                aliasSearchRange = NSRange(range, in: userAlias)
            }
        }
        if let userAbout {
            if let range = userAbout.lowercased().range(of: _searchText) {
                aboutSearchRange = NSRange(range, in: userAbout)
            }
        }
        if let userGroupAlias {
            if let range = userGroupAlias.lowercased().range(of: _searchText) {
                groupAliasSearchRange = NSRange(range, in: userGroupAlias)
            }
        }
    }
}

extension SearchUserModel: ChatSelectBottomItem {
    var bottomChatId: String { chatID }
    var bottomChatType: ChatType { chatType }
    var bottomDisplayName: String { chatName ?? chatID }
    var bottomAvatarURL: URL? { avatarURL }
}
