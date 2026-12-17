//
//  ChatMessageBaseUI.swift
//  MOSS
//

import MossKit

var CHAT_TEXT_FONT: UIFont {
    UIFont.pingFangRegular(ofSize: (SettingsServiceInstance.appTextSize))
}
let CHAT_QUOTE_TEXT_FONT = UIFont.pingFangRegular(ofSize: .bodySmall)
let CHAT_NOTIFICATION_TEXT_FONT = UIFont.pingFangRegular(ofSize: .bodySmall)

enum ChatBarStatus {
    case none
    case voice
    case emoji
    case more
    case keyboard
}

struct ChatMessageBaseUI {
    struct ChatBar {
        /// Input height based on font height
        static var inputHeight: CGFloat {
            let fontHeight = ceil(CHAT_TEXT_FONT.lineHeight)
            return fontHeight + inputTBInset * 2
        }
        static let inputTBInset = 6.0
        static let inputTBOffset = 6.0
        static let inputMaxHeight = 200.0

        static let iconWH = 30.0
        static let iconOffset = 8.0

        static let quoteHeight = 36.0
        static let quoteCloseWH = 20.0
        static let quoteLROffset = 4.0
    }

    struct Panel {
        static let animationDuration = 0.25

        static let topPadding = 8.0
        static let bottomPadding = 34.0

        static let morePanelHeight = moreCollectionHeight + topPadding + bottomPadding
        static let moreCollectionHeight = 188.0
        static let moreCellWidth = 60.0
        static let moreCellTBPadding = 8.0
        static let moreIconWH = 60.0

        static let emojiPanelHeight = emojiViewHeight + emojiButtonHeight
        static let emojiViewHeight = 240.0
        static let emojiButtonHeight = 40.0
    }
}
