//
//  SearchChannelModel.swift
//  MOSS
//

import MossClientDB
import UIKit

/// Channel search result; supports locally joined channels and remote unjoined channels
class SearchChannelModel: SearchBaseModel {
    var channelAlias: String?
    /// Member count returned by remote unjoined channel search results; empty for locally joined channels.
    var memberCount: Int?

    private var nameSearchRange: NSRange?
    private var aliasSearchRange: NSRange?

    var titleAttributeText: NSAttributedString? {
        guard let chatName else {
            return nil
        }
        var attrs: [NSAttributedString.Key: Any] = [:]
        attrs[.font] = SEARCH_TITLE_FONT
        attrs[.foregroundColor] = UIColor.textColorPrimary
        let result = NSMutableAttributedString(string: chatName, attributes: attrs)
        if let nameSearchRange {
            result.addAttribute(.foregroundColor, value: UIColor.error6, range: nameSearchRange)
        }
        return result.copy() as? NSAttributedString
    }

    var descText: String? {
        if let memberCount {
            let countText = NumberFormatter.localizedString(
                from: NSNumber(value: memberCount),
                number: .decimal
            )
            return String(
                format: "channel_member_count_titlecase".localized,
                countText
            )
        }
        if let channelAlias = nonEmptyDescText(channelAlias) {
            return String(format: "universal_label_value_format".localized, "universal_alias".localized, channelAlias)
        }
        return nil
    }

    var descAttributeText: NSAttributedString? {
        guard let channelAlias = nonEmptyDescText(channelAlias), let aliasSearchRange else {
            return nil
        }
        var attrs: [NSAttributedString.Key: Any] = [:]
        attrs[.font] = SEARCH_DESC_FONT
        attrs[.foregroundColor] = UIColor.textColorPrimary
        let attrText = NSMutableAttributedString(string: channelAlias, attributes: attrs)
        attrText.addAttribute(.foregroundColor, value: UIColor.error6, range: aliasSearchRange)
        let result = NSMutableAttributedString(string: "universal_alias".localized + "universal_label_separator".localized, attributes: attrs)
        result.append(attrText)
        return result.copy() as? NSAttributedString
    }

    // MARK: - Override

    override func updateMetadata(with metadata: SearchMetadataProtocol?) {
        super.updateMetadata(with: metadata)
        if let channelEntity = metadata as? ChannelMetadataEntity {
            chatName = nonEmptyDescText(channelEntity.name)
            channelAlias = channelEntity.remark
            calculateSearchTextRange()
        } else if let channelItem = metadata as? SearchChannelItem {
            memberCount = channelItem.memberCount
            nameSearchRange = channelItem.nameSearchRange
        }
    }

    override func calculateSearchTextRange() {
        let lowercasedSearchText = searchText.lowercased()
        if nameSearchRange == nil,
           let chatName,
           let range = chatName.lowercased().range(of: lowercasedSearchText) {
            nameSearchRange = NSRange(range, in: chatName)
        }
        if let channelAlias, let range = channelAlias.lowercased().range(of: lowercasedSearchText) {
            aliasSearchRange = NSRange(range, in: channelAlias)
        }
    }

    override func resolveDisableReason() -> DisableReason? {
        guard ChannelMemberOpr.shared.findSelf(channelId: chatID) != nil else {
            return nil
        }
        if ChannelMetadataOpr.shared.find(id: chatID)?.isAllMutedForSelf == true {
            return .channelAllMuted
        }
        if ChannelMemberOpr.shared.findSelf(channelId: chatID)?.isHidden == true {
            return .currentUserAnonymousInChannel
        }
        return nil
    }
}
