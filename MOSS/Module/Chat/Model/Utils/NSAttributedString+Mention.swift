//
//  NSAttributedString+Mention.swift
//  MOSS
//

import UIKit
import YYText

extension NSAttributedString.Key {
    static let chatMentionName = NSAttributedString.Key("moss.chat.mention.name")
    static let chatMentionPubkey = NSAttributedString.Key("moss.chat.mention.pubkey")
    static let chatMentionBinding = NSAttributedString.Key(rawValue: YYTextBindingAttributeName)
}

extension NSAttributedString {
    static let MentionAllName = "@\("group_select_mention_all_member".localized) "
    static let MentionAllPubkey = "moss_group_mention_all_pubkey"

    static func mentionAttributedString(
        mentionName: String,
        pubkey: String
    ) -> NSAttributedString {
        let attributedString = NSMutableAttributedString(
            string: mentionName,
            attributes: [
                .foregroundColor: SettingsServiceInstance.isDarkInterfaceStyle ? UIColor.white80 : UIColor.black90,
                .font: CHAT_TEXT_FONT,
                .chatMentionName: mentionName,
                .chatMentionPubkey: pubkey
            ]
        )
        let range = NSRange(location: 0, length: attributedString.length)
        let binding = YYTextBinding()
        // On backspace, delete the whole mention at once, keeping the deletion feel of the original attachment token.
        binding.deleteConfirm = false
        attributedString.yy_setTextBinding(binding, range: range)
        return attributedString
    }
}
