//
//  SearchGroupModel.swift
//  MOSS
//

/// In-group search, covering: group name, group remark, group members (username, remark, group nickname)
import MossClientDB

class SearchGroupModel: SearchBaseModel {

    var groupAlias: String?

    // Matched group members; the match may be on the original username, the remark I set for them, or their group nickname
    var memberName: String?
    var memberAlias: String?
    var memberGroupAlias: String?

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
        if let groupAlias = nonEmptyDescText(groupAlias) {
            return String(format: "universal_label_value_format".localized, "universal_alias".localized, groupAlias)
        }
        return nil
    }

    var descAttributeText: NSAttributedString? {
        var attrs: [NSAttributedString.Key: Any] = [:]
        attrs[.font] = SEARCH_DESC_FONT
        attrs[.foregroundColor] = UIColor.textColorPrimary
        if let groupAlias = nonEmptyDescText(groupAlias), let aliasSearchRange {
            let attrText = NSMutableAttributedString(string: groupAlias, attributes: attrs)
            attrText.addAttribute(.foregroundColor, value: UIColor.error6, range: aliasSearchRange)
            let result = NSMutableAttributedString(string: "universal_group_alias".localized + "universal_label_separator".localized, attributes: attrs)
            result.append(attrText)
            return result.copy() as? NSAttributedString
        }
        var memberText: String?
        var memberTextRange: NSRange?
        if let memberGroupAlias, let memberGroupAliasSearchRange {
            memberText = memberGroupAlias
            memberTextRange = memberGroupAliasSearchRange
        } else if let memberAlias, let memberAliasSearchRange {
            memberText = memberAlias
            memberTextRange = memberAliasSearchRange
        } else if let memberName, let memberNameSearchRange {
            memberText = memberName
            memberTextRange = memberNameSearchRange
        }
        if let memberText, let memberTextRange {
            let attrText = NSMutableAttributedString(string: memberText, attributes: attrs)
            attrText.addAttribute(.foregroundColor, value: UIColor.error6, range: memberTextRange)
            let result = NSMutableAttributedString(string: "universal_group_member".localized + "universal_label_separator".localized, attributes: attrs)
            result.append(attrText)
            return result.copy() as? NSAttributedString
        }
        return nil
    }

    // MARK: overrid
    override func updateMetadata(with metadata: SearchMetadataProtocol?) {
        super.updateMetadata(with: metadata)
        if let groupEntity = metadata as? GroupMetadataEntity {
            self.chatName = nonEmptyDescText(groupEntity.name)
            self.groupAlias = groupEntity.remark
        }
    }

    private var nameSearchRange: NSRange?
    private var aliasSearchRange: NSRange?
    private var memberNameSearchRange: NSRange?
    private var memberAliasSearchRange: NSRange?
    private var memberGroupAliasSearchRange: NSRange?
    override func calculateSearchTextRange() {
        let _searchText = searchText.lowercased()
        if let chatName {
            if let range = chatName.lowercased().range(of: _searchText) {
                nameSearchRange = NSRange(range, in: chatName)
            }
        }
        if let groupAlias {
            if let range = groupAlias.lowercased().range(of: _searchText) {
                aliasSearchRange = NSRange(range, in: groupAlias)
            }
        }
        if let memberName {
            if let range = memberName.lowercased().range(of: _searchText) {
                memberNameSearchRange = NSRange(range, in: memberName)
            }
        }
        if let memberAlias {
            if let range = memberAlias.lowercased().range(of: _searchText) {
                memberAliasSearchRange = NSRange(range, in: memberAlias)
            }
        }
        if let memberGroupAlias {
            if let range = memberGroupAlias.lowercased().range(of: _searchText) {
                memberGroupAliasSearchRange = NSRange(range, in: memberGroupAlias)
            }
        }
    }

    func updateSearchMember(metadata: SearchMetadataProtocol?, user: SearchUserProtocol?) {
        guard let metadata, let user else {
            return
        }
        if let userEntity = metadata as? UserMetadataEntity {
            memberName = userEntity.userName
            memberAlias = userEntity.alias
        }
        if let memberEntity = user as? GroupMemberEntity {
            memberGroupAlias = memberEntity.alias
        }
    }
}
