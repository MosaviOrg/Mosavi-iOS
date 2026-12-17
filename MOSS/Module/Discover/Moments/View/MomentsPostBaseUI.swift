//
//  MomentsPostBaseUI.swift
//  MOSS
//

import MossKit

struct MomentsPostBaseUI {
    static let commonPadding: CGFloat = 10
    static let containerPaddingTB: CGFloat = 12

    static let avatarSize: CGFloat = 40
    static let avatarPaddingR: CGFloat = 12

    struct Feed {
        static let containerPaddingLR: CGFloat = 24
        static let contentPaddingL = containerPaddingLR + avatarSize + avatarPaddingR
        /// Maximum content width in the feed
        static let maxContentWidth = SCREEN_WIDTH - contentPaddingL - containerPaddingLR
    }

    struct Detail {
        static let containerPaddingLR: CGFloat = 12
        static let contentPaddingL = containerPaddingLR + avatarSize + avatarPaddingR
        /// Maximum content width in the detail page, used for Info, Content
        static let maxContentWidth = SCREEN_WIDTH - contentPaddingL - containerPaddingLR
        /// Main body width in the detail page, used for Likes, Reply
        static let containerWidth = SCREEN_WIDTH - containerPaddingLR * 2
    }

    struct Actions {
        static let contentHeight: CGFloat = 22
    }

    struct LocalInfo {
        static let contentHeight: CGFloat = 30
    }

    struct Content {
        static let font = UIFont.pingFangRegular(ofSize: .bodyLarge)
        static var textLineHeight: CGFloat {
            return ceil(font.lineHeight)
        }

        static let singleImageMaxSize: CGFloat = 160
        static let extremeWideImageMaxSize: CGFloat = 210
        static let extremeWideImageMinSize: CGFloat = 70
        static let multiImageSize: CGFloat = 78
        static let imageSpacing: CGFloat = 5

        static let articleHeight: CGFloat = 46
        static let articleNameHeight: CGFloat = 16
    }

    struct Likes {
        static let contentPadding: CGFloat = 8
        static let likesIconSize: CGFloat = 16
        static var userNameContentMaxWidth: CGFloat {
            // Display width = width - horizontal margins - like icon - icon-to-text spacing
            return Feed.maxContentWidth - contentPadding * 2 - likesIconSize - contentPadding
        }

        static var avatarSize = 33.0
        static let avatarSpacing = 4.0
        static var avatarContentMaxWidth: CGFloat {
            // Display width = width - horizontal margins - like icon - icon-to-avatar spacing
            return Detail.containerWidth - contentPadding * 2 - likesIconSize - contentPadding
        }
    }

    struct Input {
        static let minInputHeight: CGFloat = 38
        static let maxInputHeight: CGFloat = 200
        static let inputPaddingLR: CGFloat = 10
        static let inputPaddingTB: CGFloat = 7

        static var defaultHeight: CGFloat {
            return minInputHeight + inputPaddingTB * 2
        }
    }

    struct Reply {
        static let cellPaddingLR: CGFloat = 8
        static let viewAllRepliesHeight: CGFloat = 30

        // Top and bottom margins of the reply feed cell
        static let feedPaddingTB: CGFloat = 8
        static var feedMaxWidth: CGFloat {
            // Maximum reply content width = maximum content width - horizontal margins
            return Feed.maxContentWidth - cellPaddingLR * 2
        }

        static let replyIconSize: CGFloat = 16
        static var avatarSize: CGFloat = 33
        static var avatarSpacing: CGFloat = 4
        static var nameHeight: CGFloat = 18
        static var nameBottomSpacing: CGFloat = 2
        // Detail page cell top/bottom padding
        static let detailPaddingTB: CGFloat = 4
        static var detailMaxWidth: CGFloat {
            // Maximum reply content width in the detail page = detail main body width - reply icon - icon horizontal spacing - avatar - avatar right spacing - text right margin
            return Detail.containerWidth - replyIconSize - cellPaddingLR * 2 - avatarSize - avatarSpacing - cellPaddingLR * 2
        }
    }
}
