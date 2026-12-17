//
//  MomentsPostModel+Reply.swift
//  MOSS
//

import MossClientDB

extension MomentsPostModel {

    func caclulateReplyLayout() {
        if isDetail {
            layout.replyHeight = calculateReplyDetailHeight()
        } else {
            layout.replyHeight = calculateReplyFeedHeight()
        }
    }

    func appendReplyEntity(_ entity: PostReplyEntity) {
        // When the user posts a comment, it is added via notification
        // and the same comment is also received via websocket push
        // Locked so that when these two paths run on different threads, the matching id is not missed and the comment is not inserted twice
        replyLock.lock()
        defer { replyLock.unlock() }

        if replyModels.contains(where: { $0.replyID == entity.replyId }) {
            return
        }

        let replyModel: MomentsPostReplyModel
        if isDetail {
            replyModel = MomentsPostReplyModel(detailWith: entity)
        } else {
            replyModel = MomentsPostReplyModel(with: entity)
        }
        replyModels.append(replyModel)
        repliesCount += 1
        caclulateReplyLayout()
    }

    func appendReplyEntities(_ entities: [PostReplyEntity]) {
        replyLock.lock()
        defer { replyLock.unlock() }
        // Filter out comments that already exist
        let newEntities = entities.filter { entity in
            !replyModels.contains(where: { $0.replyID == entity.replyId })
        }
        if newEntities.isEmpty {
            return
        }

        let newReplies = newEntities.map { entity -> MomentsPostReplyModel in
            if isDetail {
                return MomentsPostReplyModel(detailWith: entity)
            } else {
                return MomentsPostReplyModel(with: entity)
            }
        }
        replyModels.append(contentsOf: newReplies)
        replyModels.sort { $0.publishedAt < $1.publishedAt }
        repliesCount += newReplies.count
        caclulateReplyLayout()
    }

    func removeReplyEntity(_ replyID: String) {
        replyModels.removeAll { $0.replyID == replyID }
        repliesCount = max(0, repliesCount - 1)
        caclulateReplyLayout()
    }

    /// Height of the comment tableview in the list page
    private func calculateReplyFeedHeight() -> CGFloat {
        if replyModels.isEmpty {
            return 0
        }
        // Visible comments
        let visibleReplies = Array(replyModels.prefix(AppSettings.Moments.maxVisibleReplies))
        var totalHeight: CGFloat = 0
        for reply in visibleReplies {
            totalHeight += reply.layout.feedCellHeight
        }
        // Add top margin
        totalHeight += MomentsPostBaseUI.Reply.feedPaddingTB

        if repliesCount > AppSettings.Moments.maxVisibleReplies {
            // If the visible count is exceeded, show the "view all replies" button
            totalHeight += MomentsPostBaseUI.Reply.viewAllRepliesHeight
        }

        return totalHeight
    }

    /// Height of the comment tableview in the detail page
    private func calculateReplyDetailHeight() -> CGFloat {
        if replyModels.isEmpty {
            return 0
        }
        var totalHeight: CGFloat = 0
        for reply in replyModels {
            totalHeight += reply.layout.detailCellHeight
        }
        // Add top and bottom margins
        totalHeight += MomentsPostBaseUI.Reply.detailPaddingTB * 2
        return totalHeight
    }

}
