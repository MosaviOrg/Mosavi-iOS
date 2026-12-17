//
//  MessageTeamContentModel.swift
//  MOSS
//

import MossClientDB
import MossKit
import SDWebImage

/// Mosavi team message model
class MessageTeamContentModel: MessageModel {

    var plaintext: String = ""
    var contents: [Content] = []

    // MARK: - override

    override var quoteText: String {
        let prefix = super.quoteText
        return prefix + plaintext.cleanAndReplaceNewlines()
    }

    override var cellQuoteText: String {
        return quoteText
    }

    override func updateWithEntity(entity: MessageEntity) {
        super.updateWithEntity(entity: entity)
        plaintext = entity.plaintext
        buildContents(entity: entity)
    }

    override func calculateLayout() {
        super.calculateLayout()
        layoutModel.containerAvatarOffset = MessageCellBaseUI.Text.angleLeftOffset
        calculateContentSize()
        updateContentsLayout()
    }

    // MARK: - Private

    private func buildContents(entity: MessageEntity) {
        let parsedTexts = entity.parsedTexts
        var _contents: [Content] = []
        var attrText = NSMutableAttributedString()
        parsedTexts.forEach { parsedText in
            switch parsedText {
            case .nprofile(let content, _),
                 .nrelay(let content, _),
                 .nevent(let content, _),
                 .naddr(let content, _),
                 .npub(let content, _),
                 .note(let content, _):
                let _attrText = NSAttributedString(string: content, attributes: textAttributes)
                attrText.append(_attrText)
            case .link(let content, let url):
                let _attrText = NSMutableAttributedString(string: content, attributes: linkAttributes)
                _attrText.addAttributes([.link: url], range: NSRange(location: 0, length: _attrText.length))
                attrText.append(_attrText)
            case .image(_, let url, let width, let height):
                // build Text and clear attrText
                if attrText.length > 0 {
                    var text = Text(attrText: (AttributedString(attrText)))
                    text.contentID = "\(entity.id)_\(_contents.count)"
                    _contents.append(text)
                    attrText = NSMutableAttributedString()
                }
                let width = width ?? 160.0
                let height = height ?? 160.0
                var image = Image(url: url, width: width, height: height)
                image.contentID = "\(entity.id)_\(_contents.count)"
                _contents.append(image)
            case .text(let content):
                let _attrText = NSAttributedString(string: content, attributes: textAttributes)
                attrText.append(_attrText)
            }
        }
        if attrText.length > 0 {
            var text = Text(attrText: (AttributedString(attrText)))
            text.contentID = "\(entity.id)_\(_contents.count)"
            _contents.append(text)
        }
        contents = _contents
    }

    private let edgeInset = MessageCellBaseUI.Text.edgeInset
    private let minHeight = MessageCellBaseUI.Text.minHeight
    private let angleWidth = MessageCellBaseUI.Text.angleWidth
    private let contentOffset: CGFloat = 10.0

    private let maxWidth = ceil(SCREEN_WIDTH * 0.70)
    private let maxImageWH: CGFloat = 160.0
    private var maxTextWidth: CGFloat { maxWidth - edgeInset * 2.0 - angleWidth }

    private func calculateContentSize() {
        var contentWidth: CGFloat = 0.0
        var contentHeight: CGFloat = 0.0
        contents.forEach { content in
            switch content {
            case let text as Text:
                let textSize = layoutModel.calculateTextSize(for: text.attrText, maxWidth: maxTextWidth)
                let textWidth = ceil(textSize.width)
                let textHeight = ceil(textSize.height)
                contentHeight += textHeight + contentOffset
                contentWidth = max(contentWidth, textWidth)
            case let image as Image:
                let whScale = image.width / image.height
                let imgWidth: CGFloat
                let imgHeight: CGFloat
                if whScale > 1.0 {
                    // width > height
                    imgWidth = ceil(min(image.width, maxImageWH))
                    imgHeight = ceil(imgWidth / whScale)
                } else {
                    // width <= height
                    imgHeight = ceil(min(image.height, maxImageWH))
                    imgWidth = ceil(imgHeight * whScale)
                }
                contentHeight += imgHeight + contentOffset
                // set maxTextWidth if image exists
                contentWidth = max(contentWidth, imgWidth)
            default:
                break
            }
        }
        contentHeight -= contentOffset // remove last offset
        let width = ceil(contentWidth) + edgeInset * 2.0 + angleWidth
        let height = max(ceil(contentHeight) + edgeInset * 2.0, minHeight)
        layoutModel.containerSize = .init(width: width, height: height)
    }

    private func updateContentsLayout() {
        let contentWidth = layoutModel.containerSize.width - edgeInset * 2.0 - angleWidth
        var lastY: CGFloat = 4.0
        var _contents: [Content] = []
        contents.forEach { content in
            switch content {
            case let text as Text:
                var _text = text
                let textSize = layoutModel.calculateTextSize(for: text.attrText, maxWidth: maxTextWidth)
                let textHeight = ceil(textSize.height)
                _text.rect = .init(x: 4.0, y: lastY, width: contentWidth, height: textHeight)
                _contents.append(_text)
                lastY += textHeight + contentOffset
            case let image as Image:
                var _image = image
                let whScale = image.width / image.height
                let imgWidth: CGFloat
                let imgHeight: CGFloat
                if whScale > 1.0 {
                    // width > height
                    imgWidth = ceil(min(image.width, maxImageWH))
                    imgHeight = ceil(imgWidth / whScale)
                } else {
                    // width <= height
                    imgHeight = ceil(min(image.height, maxImageWH))
                    imgWidth = ceil(imgHeight * whScale)
                }
                _image.rect = .init(x: 4.0, y: lastY, width: imgWidth, height: imgHeight)
                _contents.append(_image)
                lastY += imgHeight + contentOffset
            default:
                break
            }
        }
        self.contents = _contents
    }
}
