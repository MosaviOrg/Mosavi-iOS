//
//  ChatBar+YYText.swift
//  MOSS
//

import Foundation
import UIKit
import MossKit
import YYText

final class ChatBarTextView: YYTextView {
    var insertNewLineAction: (() -> Void)?

    override func buildMenu(with builder: UIMenuBuilder) {
        super.buildMenu(with: builder)
        guard isEditable else {
            return
        }
        builder.remove(menu: .chatBarNewLine)
        let command = UICommand(
            title: "chat_panel_message_menu_new_line".localized,
            action: #selector(insertNewLineFromMenu(_:))
        )
        let menu = UIMenu(
            title: "",
            identifier: .chatBarNewLine,
            options: .displayInline,
            children: [command]
        )
        builder.insertChild(menu, atStartOfMenu: .standardEdit)
    }

    override func canPerformAction(_ action: Selector, withSender sender: Any?) -> Bool {
        if action == #selector(insertNewLineFromMenu(_:)) {
            return isEditable
        }
        return super.canPerformAction(action, withSender: sender)
    }

    @objc
    func insertNewLineFromMenu(_ sender: Any?) {
        insertNewLineAction?()
    }
}

private extension UIMenu.Identifier {
    static let chatBarNewLine = UIMenu.Identifier("moss.chatbar.newline")
}

extension ChatBar {

    // MARK: - Configuration

    func makeChatBarLinePositionModifier() -> YYTextLinePositionModifier {
        return ChatBarLinePositionModifier(fixedLineHeight: yyTextFixedLineHeight)
    }

    // MARK: - Layout

    func currentTextHeight() -> CGFloat {
        let rowCount = max(CGFloat(currentTextRowCount()), 1.0)
        let verticalInset = textView.textContainerInset.top + textView.textContainerInset.bottom
        // Use a fixed line height to compute the input area height, so emoji glyph bounds do not make multi-line height jump.
        return yyTextFixedLineHeight * rowCount + verticalInset
    }

    private var yyTextFixedLineHeight: CGFloat {
        return ceil(CHAT_TEXT_FONT.lineHeight)
    }

    private func currentTextRowCount() -> UInt {
        let attributedText = currentAttributedText
        guard attributedText.length > 0 else {
            return 1
        }
        return max(textView.textLayout?.rowCount ?? 0, 1)
    }
}

// MARK: - Line Position Modifier

private final class ChatBarLinePositionModifier: NSObject, YYTextLinePositionModifier {
    private let fixedLineHeight: CGFloat
    private let baselineRatio: CGFloat

    init(fixedLineHeight: CGFloat, baselineRatio: CGFloat = 0.78) {
        self.fixedLineHeight = fixedLineHeight
        self.baselineRatio = baselineRatio
        super.init()
    }

    func modifyLines(_ lines: [YYTextLine], fromText text: NSAttributedString, in container: YYTextContainer) {
        for line in lines {
            var position = line.position
            // YYText's default simple modifier 0.9 baseline pushes single-line ChatBar text downward.
            position.y = CGFloat(line.row) * fixedLineHeight + fixedLineHeight * baselineRatio + container.insets.top
            line.position = position
        }
    }

    func copy(with zone: NSZone? = nil) -> Any {
        return ChatBarLinePositionModifier(
            fixedLineHeight: fixedLineHeight,
            baselineRatio: baselineRatio
        )
    }
}
