//
//  MomentsPostLikesLayoutModel.swift
//  MOSS
//

import YYText

class MomentsPostLikesLayoutModel {

    // MARK: Feed

    private(set) var textViewSize: CGSize = .zero
    var feedHeight: CGFloat {
        // Likes list text height + vertical insets
        if textViewSize.height > 0 {
            return textViewSize.height + MomentsPostBaseUI.Likes.contentPadding * 2
        }
        return 0
    }

    /// Calculates the height of the liked-users name list
    func calculateLayout(attributedString: NSAttributedString) {
        let maxWidth = MomentsPostBaseUI.Likes.userNameContentMaxWidth
        let container = YYTextContainer(size: CGSize(width: maxWidth, height: CGFloat.greatestFiniteMagnitude))
        if let layout = YYTextLayout(container: container, text: attributedString) {
            textViewSize = .init(width: maxWidth, height: layout.textBoundingSize.height)
        } else {
            textViewSize = .zero
        }
    }

    // MARK: Detail

    private(set) var avatarHeight: CGFloat = 0
    var detailHeight: CGFloat {
        if avatarHeight > 0 {
            return avatarHeight + MomentsPostBaseUI.Likes.contentPadding * 2
        }
        return 0
    }

    func calculateLayoutForDetail(count: Int) {
        let maxWidth = MomentsPostBaseUI.Likes.avatarContentMaxWidth
        let avatarSize = MomentsPostBaseUI.Likes.avatarSize
        let avatarPadding = MomentsPostBaseUI.Likes.avatarSpacing
        // Calculate the line count
        let itemsPerRow = Int((maxWidth + avatarPadding) / (avatarSize + avatarPadding))
        let rowCount = (count + itemsPerRow - 1) / itemsPerRow
        // Calculate the total height
        avatarHeight = CGFloat(rowCount) * avatarSize + CGFloat(max(0, rowCount - 1)) * avatarPadding
    }
}
