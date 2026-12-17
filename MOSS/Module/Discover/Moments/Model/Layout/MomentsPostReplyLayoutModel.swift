//
//  MomentsPostReplyLayoutModel.swift
//  MOSS
//

class MomentsPostReplyLayoutModel {
    private(set) var textLayout = MomentsPostTextLayoutModel(
        maxNumberOfLines: AppSettings.Moments.maxNumberOfReplyLine,
        textLineHeight: MomentsPostReplyModel.lineHeight
    )

    /// Cell height of a comment in the feed list
    var feedCellHeight: CGFloat {
        var h: CGFloat = 0
        h += MomentsPostBaseUI.Reply.feedPaddingTB  // Bottom margin
        h += textLayout.textViewRenderHeight
        return h
    }

    /// Cell height of a comment in the detail page
    var detailCellHeight: CGFloat {
        var h: CGFloat = 0
        h += MomentsPostBaseUI.Reply.detailPaddingTB * 2
        h += MomentsPostBaseUI.Reply.nameHeight
        h += MomentsPostBaseUI.Reply.nameBottomSpacing
        h += textLayout.textViewRenderHeight
        return h
    }
}
