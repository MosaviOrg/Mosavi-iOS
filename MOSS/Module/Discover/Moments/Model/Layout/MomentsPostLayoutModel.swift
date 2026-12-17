//
//  MomentsPostLayoutModel.swift
//  MOSS
//

class MomentsPostLayoutModel {
    /// Avatar and nickname
    var infoHeight: CGFloat {
        MomentsPostBaseUI.avatarSize
    }
    var infoAreaHeight: CGFloat {
        infoHeight + MomentsPostBaseUI.containerPaddingTB
    }
    /// Body text
    var contentHeight: CGFloat = 0
    var contentAreaHeight: CGFloat {
        contentHeight + MomentsPostBaseUI.commonPadding
    }
    /// Action bar
    var actionsHeight: CGFloat {
        MomentsPostBaseUI.Actions.contentHeight
    }
    var actionsFeedHeight: CGFloat {
        actionsHeight + MomentsPostBaseUI.commonPadding
    }
    /// For detail
    var actionsDetailHeight: CGFloat {
        actionsHeight + MomentsPostBaseUI.commonPadding + MomentsPostBaseUI.containerPaddingTB
    }
    /// Status bar for posts being sent
    var localInfoHeight: CGFloat = 0
    var localInfoAreaHeight: CGFloat {
        localInfoHeight > 0 ? (localInfoHeight + MomentsPostBaseUI.commonPadding) : 0
    }

    /// Height of the likes list
    var likesHeight: CGFloat = 0
    var likesAreaHeight: CGFloat {
        likesHeight > 0 ? (likesHeight + MomentsPostBaseUI.commonPadding) : 0
    }

    /// Height of the whole comment list
    var replyHeight: CGFloat = 0
    var replyAreaHeight: CGFloat {
        if replyHeight == 0 {
            return 0
        }
        if likesHeight == 0 {
            // If there is no likes list, the comment area needs extra outer margin
            return replyHeight + MomentsPostBaseUI.commonPadding
        }
        return replyHeight
    }

    var cellHeight: CGFloat {
        var height = 0.0
        height += infoAreaHeight        // Avatar and nickname height
        height += contentAreaHeight     // Body text height
        height += actionsFeedHeight     // Action bar height
        height += localInfoAreaHeight   // Sending status bar height
        height += likesAreaHeight       // Likes list height
        height += replyAreaHeight       // Comment list height
        height += MomentsPostBaseUI.containerPaddingTB // Bottom padding
        return height
    }
}
