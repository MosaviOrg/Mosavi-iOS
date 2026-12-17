//
//  ChatCallBaseUI.swift
//  MOSS
//

import Foundation

struct ChatCallBaseUI {
    struct NavBar {
        static let height = 44.0
        static let iconWH = 24.0
        static let lrOffset = 24.0
    }

    struct Control {
        static let bottomPadding = 92.0
        static let height = iconWH * 2.0 + iconOffset

        /// How long the operation layer stays after the last tap when the DM call main picture has video.
        static let autoHideDelay = 5.0
        /// Fade in and fade out duration when the operation layer is shown and hidden.
        static let fadeAnimationDuration = 0.25

        static let iconWH = 72.0
        static let offset = 32.0
        static let iconOffset = 28.0
        static let centerOffset = 24.0

        static let iconMinWH = 64.0
        static let iconMinOffset = 16.0
    }

    struct Popup {
        static let height = 80.0
        static let topPadding = 4.0
        static let lrPadding = 16.0

        static let avatarWH = 48.0
        static let lrOffset = 8.0
        static let iconWH = 40.0
        static let iconOffset = 16.0
    }

    struct Calling {
        static let popupWidth = 100.0
        static let popupHeight = 160.0
        static let popupAvatarWH = 40.0

        static let lrPadding = 12.0
    }

    struct Group {
        static let callingMemberWH = 125.0
        static let callingMemberBP = 9.0 // bottom padding

        static let waitingPopupHeight = 122.0

        static let callingPopupWidth = 70.0
        static let callingPopupHeight = 90.0
    }
}
