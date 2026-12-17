//
//  MessageTeamContentPreviewer+Data.swift
//  MOSS
//

import MossClientDB
import MossKit

extension MessageTeamContentPreviewer {
    func buildContents(entity: MessageEntity) {
        let parsedTexts = entity.parsedTexts
        var _contents: [MessageTeamContentModel.Content] = []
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
                let width = width ?? 160.0
                let height = height ?? 160.0
                let image = MessageTeamContentModel.Image(url: url, width: width, height: height)
                // build Text and clear attrText
                if attrText.length > 0 {
                    let text = MessageTeamContentModel.Text(attrText: (AttributedString(attrText)))
                    _contents.append(text)
                    attrText = NSMutableAttributedString()
                }
                _contents.append(image)
            case .text(let content):
                let _attrText = NSAttributedString(string: content, attributes: textAttributes)
                attrText.append(_attrText)
            }
        }
        if attrText.length > 0 {
            let text = MessageTeamContentModel.Text(attrText: (AttributedString(attrText)))
            _contents.append(text)
        }
        contents = _contents
    }

    func calculateLayout() {
        var _contentHeight: CGFloat = 0.0
        var lastY: CGFloat = 4.0
        var _contents: [MessageTeamContentModel.Content] = []
        contents.forEach { content in
            switch content {
            case let text as MessageTeamContentModel.Text:
                var _text = text
                let textSize = textRect(attrText: text.attrText, maxWidth: contentWidth)
                let textHeight = ceil(textSize.height)
                _text.rect = .init(x: 4.0, y: lastY, width: contentWidth, height: textHeight)
                _contents.append(_text)
                _contentHeight += textHeight + contentOffset
                lastY += textHeight + contentOffset
            case let image as MessageTeamContentModel.Image:
                var _image = image
                let imgWidth = contentWidth
                let imgHeight = image.height / image.width * imgWidth
                _image.rect = .init(x: 4.0, y: lastY, width: imgWidth, height: imgHeight)
                _contents.append(_image)
                _contentHeight += imgHeight + contentOffset
                lastY += imgHeight + contentOffset
            default:
                break
            }
        }
        _contentHeight -= contentOffset // remove last offset
        contentHeight = _contentHeight
        contents = _contents
    }

    private func textRect(attrText: AttributedString, maxWidth: CGFloat) -> CGRect {
        let textStorage = NSTextStorage(attrText)
        let textContainer = NSTextContainer(size: .init(width: maxWidth, height: .greatestFiniteMagnitude))
        let layoutManager = NSLayoutManager()
        layoutManager.addTextContainer(textContainer)
        textStorage.addLayoutManager(layoutManager)

        return layoutManager.usedRect(for: textContainer)
    }

    private var fontSize: CGFloat {
        SettingsServiceInstance.appTextSize + 2.0
    }
    private var font: UIFont { .pingFangRegular(ofSize: fontSize) }
    private var contentOffset: CGFloat { 12.0 }

    private var textAttributes: [NSAttributedString.Key: Any] {
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.minimumLineHeight = ceil(font.lineHeight)
        paragraphStyle.maximumLineHeight = ceil(font.lineHeight)
        return [
            .font: font,
            .paragraphStyle: paragraphStyle,
            .foregroundColor: UIColor.textColorPrimary
        ]
    }

    private var linkAttributes: [NSAttributedString.Key: Any] {
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.minimumLineHeight = ceil(font.lineHeight)
        paragraphStyle.maximumLineHeight = ceil(font.lineHeight)
        return [
            .font: font,
            .paragraphStyle: paragraphStyle,
            .foregroundColor: UIColor.friend3
        ]
    }
}
