//
//  MessageCellBaseUI.swift
//  MOSS
//

struct MessageCellBaseUI {
    static let cellTBInset = 8.0
    static let cellLRInset = 12.0
    static let systemCellTBInset = 4.0

    static let containerDefaultWidth = 200.0
    static let avatarWH = 38.0
    static let avatarContainerOffset = 12.0

    static let timeOffset = 4.0
    static let statusViewWH = 20.0

    struct Name {
        static let height = 18.0
        static let bottomOffset = 4.0
    }

    struct Quote {
        static let cellOffset = 4.0
        static let textMinHeight = 18.0
        static let textMaxHeight = 36.0
        static let contentHeight = 44.0
        static let imageWH = 32.0
        static let lrPadding = 8.0
    }

    struct Text {
        static let minHeight = 38.0
        static let edgeInset = 4.0
        static let angleLeftOffset = 7.0
        static let angleWidth = 5.0
        static let angleMaxTopOffset = 14.0
        static let angleMinTopOffset = 6.0
    }

    struct Contact {
        static let LROffset = 10.0
        static let TBOffset = 8.0
        static let avatarWH = 40.0
        static let avatarPadding = 4.0
    }

    struct Media {
        static let statusIconWH = 48.0
        static let playIconWH = 24.0
        static let voiceIconWH = 18.0
        static let voiceIconOffset = 8.0
    }

    struct Notification {
        static let cellTBPadding = 4.0
        static let lineHeight = 18.0
        static let countDownWH = 14.0
        static let emojiSize = 12.0
        static let labelCountdownSpacing = 4.0
    }

    struct Call {
        static let lrOffset = 8.0
        static let iconWH = 24.0
    }

    struct Group {
        static let lrOffset = 10.0
        static let tbOffset = 8.0
        static let avatarWH = 48.0
        static let offset = 4.0
    }
}
