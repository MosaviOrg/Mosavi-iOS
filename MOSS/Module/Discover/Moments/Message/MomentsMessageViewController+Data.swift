//
//  MomentsMessageViewController+Data.swift
//  MOSS
//

import MossClientDB
import MossKit

extension MomentsMessageViewController {
    var momentsInteractionOpr: MomentsInteractionOpr {
        return MomentsInteractionOpr.shared
    }

    func initData() {
        var lastReadAt: Int64?
        // On the new-messages page, query data newer than lastReadAt
        if pageType == .new {
            lastReadAt = SettingsOpr.shared.findByName(name: .lastReadAtOfMomentsInteraction)
            lastReadAtBeforeIntoVC = lastReadAt
        }
        MMILog("MomentsMessageViewController initData lastReadAt: \(String(describing: lastReadAt)), pageType: \(pageType)")
        let data = momentsInteractionOpr.list(lastReadAt: lastReadAt, limit: LIMIT)
        self.messageList = data.compactMap { convertToModel($0) }

        // If the data count is below the limit, disable load more
        if data.count < LIMIT {
            enableFooterLoadMore(enable: false)
        }

        reloadData()
        // Clear the unread message indicator
        momentsService?.subscriber?.resetInteractionData()
        // Record the last visit time
        if let lastInsertedAt = messageList.first?.insertedAt {
            try? SettingsOpr.shared.upsert(name: .lastReadAtOfMomentsInteraction, value: lastInsertedAt)
        }
    }

    func reloadData() {
        DispatchQueue.asyncMain {
            self.tableView.reloadData()
        }
    }

    func convertToModel(_ entity: MomentsInteractionEntity) -> MomentsMessageModel? {
        do {
            if entity.likes != nil {
                let model = try MomentsMessageLikesModel(with: entity)
                return model
            } else if entity.reply != nil {
                let model = try MomentsMessageReplyModel(with: entity)
                return model
            }
            return nil
        } catch {
            MMELog("MomentsMessageViewController Failed to convert interaction entity: \(entity) to model: \(error)")
            return nil
        }
    }

    func convertToModel(_ data: [MomentsInteractionMessageItem]) -> [MomentsMessageModel] {
        var models: [MomentsMessageModel] = []
        for item in data {
            if let likes = item.likePost {
                let model = MomentsMessageLikesModel(post: item.rootPost, likes: likes)
                models.append(model)
            } else if let reply = item.replyPost {
                let model = MomentsMessageReplyModel(post: item.rootPost, reply: reply)
                models.append(model)
            }
        }
        return models
    }

    // MARK: - Footer Load More

    /// Automatically loads more data when the user scrolls to the bottom
    @objc func beginFooterLoadMore() {
        Task {
            loadMore()
        }
    }

    func loadMore() {
        guard let lastInsertedAt = messageList.last?.insertedAt else {
            return
        }
        var lastReadAt: Int64?
        // On the new-messages page, query data newer than lastReadAt
        if pageType == .new {
            lastReadAt = lastReadAtBeforeIntoVC
        }

        let data = momentsInteractionOpr.list(until: lastInsertedAt, lastReadAt: lastReadAt, limit: LIMIT)
        let models = data.compactMap { convertToModel($0) }
        self.messageList.append(contentsOf: models)
        endFooterLoadMore(hasMore: data.count == LIMIT)
        reloadData()
    }

    /// Allow scroll loading of more
    func enableFooterLoadMore(enable: Bool) {
        if enable {
            tableView.mj_footer = loadFooter
        } else {
            tableView.mj_footer?.endRefreshing()
            tableView.mj_footer = nil
        }
    }

    /// End scroll loading
    func endFooterLoadMore(hasMore: Bool = true) {
        if hasMore {
            tableView.mj_footer?.endRefreshing()
        } else {
            tableView.mj_footer?.endRefreshing()
            tableView.mj_footer = nil
        }
    }
}
