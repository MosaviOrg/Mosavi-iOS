//
//  MomentsMessageCellType.swift
//  MOSS
//

import MossClientUI
import MossKit

enum MomentsMessageCellType: CaseIterable {
    case message
    case likesMessage
    case replyMessage
    case allMessageButton

    var cellClass: BaseTableViewCell.Type {
        switch self {
        case .message:
            return MomentsMessageBaseCell.self
        case .likesMessage:
            return MomentsMessageLikesCell.self
        case .replyMessage:
            return MomentsMessageReplyCell.self
        case .allMessageButton:
            return MomentsMessageAllButtonCell.self
        }
    }

    var cellIdentifier: String {
        return cellClass.cellIdentifier
    }
}

struct MomentsMessageBaseUI {
    static let commonPadding: CGFloat = 10
    static let commonSpacing: CGFloat = 8
    /// Vertical spacing of the middle like/comment content
    static let containerSpacing: CGFloat = 2
    static let avatarSize: CGFloat = 43
    static let postContainerSize: CGFloat = 56
    static let likesIconSize: CGFloat = 16
    static let nameLabelLineHeight: CGFloat = 20
    static let timeLabelLineHeight: CGFloat = 16

    static var maxContainerWidth: CGFloat {
        // Screen width - horizontal margins - avatar width - avatar-to-content spacing - content-to-post spacing - post content width
        return SCREEN_WIDTH - commonPadding * 2 - avatarSize - commonSpacing * 2 - postContainerSize
    }

    static var cellHeightWithoutContent: CGFloat {
        // Vertical margins + nickname line height + time line height + content-to-nickname spacing + content-to-time spacing
        return commonPadding * 2 + nameLabelLineHeight + timeLabelLineHeight + 2 * containerSpacing
    }

    static func cellHeight(with contentHeight: CGFloat) -> CGFloat {
        return cellHeightWithoutContent + contentHeight
    }
}
