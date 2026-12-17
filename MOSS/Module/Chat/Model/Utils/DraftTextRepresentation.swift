//
//  DraftTextRepresentation.swift
//  MOSS
//

import UIKit

enum DraftTextElement: Codable {
    case text(String)
    case mention(Mention)

    // Mention struct, stores mention-related info
    struct Mention: Codable {
        let name: String
        let pubkey: String
        let range: NSRange
    }
}

// Converts NSAttributedString to a DraftTextElement array
struct DraftTextRepresentation: Codable {
    var elements: [DraftTextElement]

    init(attributedString: NSAttributedString) {
        elements = []

        attributedString.enumerateAttribute(.chatMentionBinding, in: NSRange(location: 0, length: attributedString.length), options: []) { binding, range, _ in
            if binding != nil,
               let pubkey = attributedString.attribute(.chatMentionPubkey, at: range.location, effectiveRange: nil) as? String {
                let name = attributedString.attribute(.chatMentionName, at: range.location, effectiveRange: nil) as? String
                    ?? (attributedString.string as NSString).substring(with: range)
                let mention = DraftTextElement.Mention(name: name, pubkey: pubkey, range: range)
                elements.append(.mention(mention))
            } else {
                let substring = (attributedString.string as NSString).substring(with: range)
                elements.append(.text(substring))
            }
        }
    }

    // Converts elements back to NSAttributedString
    func toAttributedString() -> NSAttributedString {
        let attributedString = NSMutableAttributedString()
        let defaultAttributes: [NSAttributedString.Key: Any] = [
            .foregroundColor: UIColor.textColorPrimary,
            .font: CHAT_TEXT_FONT
        ]
        for element in elements {
            switch element {
            case .text(let text):
                attributedString.append(NSAttributedString(string: text, attributes: defaultAttributes))
            case .mention(let mention):
                let mentionText = NSAttributedString.mentionAttributedString(
                    mentionName: mention.name,
                    pubkey: mention.pubkey
                )
                attributedString.append(mentionText)
            }
        }

        return attributedString
    }

    // Converts elements to a plain text string
    func toString() -> String {
        var plainText = ""
        for element in elements {
            switch element {
            case .text(let text):
                plainText.append(text)
            case .mention(let mention):
                plainText.append(mention.name)
            }
        }
        return plainText
    }

    func toPreviewString(limit: Int = 200) -> String {
        var plainText = ""
        for element in elements {
            let text: String
            switch element {
            case .text(let value):
                text = value
            case .mention(let mention):
                text = mention.name
            }

            if appendPreviewText(text, to: &plainText, limit: limit) == false {
                return plainText + "..."
            }
        }
        return plainText
    }

    private func appendPreviewText(_ text: String, to plainText: inout String, limit: Int) -> Bool {
        let remainingCount = limit - plainText.count
        guard remainingCount > 0 else {
            return false
        }
        guard let limitIndex = text.index(text.startIndex, offsetBy: remainingCount, limitedBy: text.endIndex) else {
            plainText.append(text)
            return true
        }
        if limitIndex == text.endIndex {
            plainText.append(text)
            return true
        }
        plainText.append(contentsOf: text[..<limitIndex])
        return false
    }
}

/// Records info about a message being re-edited
struct MessageReeditData: Codable {
    var elements: [DraftTextElement]
    var quoteMessageId: String?

    init(attributedString: NSAttributedString, quoteMessageId: String? = nil) {
        elements = []
        self.quoteMessageId = quoteMessageId

        attributedString.enumerateAttribute(.chatMentionBinding, in: NSRange(location: 0, length: attributedString.length), options: []) { binding, range, _ in
            if binding != nil,
               let pubkey = attributedString.attribute(.chatMentionPubkey, at: range.location, effectiveRange: nil) as? String {
                let name = attributedString.attribute(.chatMentionName, at: range.location, effectiveRange: nil) as? String
                    ?? (attributedString.string as NSString).substring(with: range)
                let mention = DraftTextElement.Mention(name: name, pubkey: pubkey, range: range)
                elements.append(.mention(mention))
            } else {
                let substring = (attributedString.string as NSString).substring(with: range)
                elements.append(.text(substring))
            }
        }
    }

    // Converts elements back to NSAttributedString
    func toAttributedString() -> NSAttributedString {
        let attributedString = NSMutableAttributedString()
        let defaultAttributes: [NSAttributedString.Key: Any] = [
            .foregroundColor: UIColor.textColorPrimary,
            .font: CHAT_TEXT_FONT
        ]
        for element in elements {
            switch element {
            case .text(let text):
                attributedString.append(NSAttributedString(string: text, attributes: defaultAttributes))
            case .mention(let mention):
                let mentionText = NSAttributedString.mentionAttributedString(
                    mentionName: mention.name,
                    pubkey: mention.pubkey
                )
                attributedString.append(mentionText)
            }
        }

        return attributedString
    }

    // Converts elements to a plain text string
    func toString() -> String {
        var plainText = ""
        for element in elements {
            switch element {
            case .text(let text):
                plainText.append(text)
            case .mention(let mention):
                plainText.append(mention.name)
            }
        }
        return plainText
    }

    func toJsonData() throws -> Data {
        let data = try JSONEncoder().encode(self)
        return data
    }

    static func from(_ data: Data) throws -> Self {
        let result = try JSONDecoder().decode(Self.self, from: data)
        return result
    }
}
