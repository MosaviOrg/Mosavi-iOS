//
//  MomentsPostContentModel.swift
//  MOSS
//

import MossClientDB
import MossClientUI
import MossKit
import YYText

class MomentsPostContentModel: Copyable {
    static let LINK_FONT_COLOR: UIColor = UIColor.textColorMoments
    static let TEXT_FONT_COLOR: UIColor = UIColor.textColorSecondary

    /// Plain body text style
    var textAttributes: [NSAttributedString.Key: Any] {
        return [
            .foregroundColor: Self.TEXT_FONT_COLOR.resolvedAppearanceColor,
            .font: MomentsPostBaseUI.Content.font
        ]
    }
    /// Link text style
    var linkAttributes: [NSAttributedString.Key: Any] {
        return [
            .foregroundColor: Self.LINK_FONT_COLOR.resolvedAppearanceColor,
            .font: MomentsPostBaseUI.Content.font
        ]
    }

    let layout = MomentsPostContentLayoutModel()

    var content: String = ""
    var parsedTexts: [ParsedText] = []
    var attributedText = NSAttributedString()

    var mediaList: [MomentsPostMediaItem] = []

    convenience init(with entity: PostEntity) {
        self.init()
        self.layout.textLayout.maxWidth = MomentsPostBaseUI.Feed.maxContentWidth
        updateModel(with: entity)
    }

    func updateModel(with entity: PostEntity) {
        self.content = entity.content
        self.parsedTexts = entity.parsedTexts
        self.mediaList = entity.mediaList
        buildContents()
        calculateLayout()
    }

    func calculateLayout() {
        layout.calculateLayout(attributedText: attributedText, mediaList: mediaList)
    }

    // MARK: - Text

    func buildContents() {
        self.attributedText = generateAttributedText(self.parsedTexts)
    }

    func generateAttributedText(_ parsedTexts: [ParsedText]) -> NSAttributedString {
        let mutableText = NSMutableAttributedString()

        for parsedText in parsedTexts {
            switch parsedText {
            case .link(let content, let url), .image(let content, let url, _, _):
                // Add special styling and tap attributes for links and images
                var attributes = linkAttributes
                attributes[.link] = url
                let range = NSRange(location: mutableText.length, length: content.count)
                let linkText = NSAttributedString(string: content, attributes: attributes)
                mutableText.append(linkText)
                // Add highlight
                let highlight = YYTextHighlight()
                highlight.tapAction = { _, _, _, _ in
                    UIApplication.shared.open(url, options: [:], completionHandler: nil)
                }
                mutableText.yy_setTextHighlight(highlight, range: range)

            case .text(let content):
                // Apply basic styling to plain text
                let regularText = NSAttributedString(string: content, attributes: textAttributes)
                mutableText.append(regularText)

            // All other types are treated as plain text - similar cases merged
            case .nprofile(let content, _),
                .nrelay(let content, _),
                .nevent(let content, _),
                .naddr(let content, _),
                .npub(let content, _),
                .note(let content, _):
                mutableText.append(NSAttributedString(string: content, attributes: textAttributes))
            }
        }
        return mutableText
    }
}
