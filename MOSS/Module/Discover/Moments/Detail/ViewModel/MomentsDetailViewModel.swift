//
//  MomentsDetailViewModel.swift
//  MOSS
//

import MossClientNet

import MossClientDB
import MossKit
import MossNostrKit

class MomentsDetailViewModel {

    var keyPair: KeyPair? {
        return AccountServiceInstance()?.keyPair
    }

    var apiService: MossApiService?
    var postOperator: MomentsPostOperator?

    let postID: String
    init(postID: String) {
        self.postID = postID
        if let keyPair {
            apiService = MossApiService(keyPair: keyPair)
            postOperator = MomentsPostOperator(keyPair: keyPair)
        }
    }

    private(set) var postModel: MomentsPostModel?

    func update(with feedModel: MomentsPostModel) async {
        postModel = feedModel.copyAsDetail()
        replyCursor = postModel?.replyModels.last?.replyID
    }

    func fetchPostDetail() async throws {
        let data = try await apiService?.fetchPostDetail(postID: postID)
        guard let data else {
            return
        }
        let entity = data.transformToPostEntity()
        // update db and model
        try? PostOpr.shared.updatePost(entity)
        if let postModel {
            postModel.updateModel(with: entity)
        } else {
            postModel = MomentsPostModel(detailPostEntity: entity)
        }
        replyCursor = postModel?.replyModels.last?.replyID
    }

    func deletePostModel() {
        postModel = nil
    }

    /// Cursor for loading more comments
    var replyCursor: String?

    /// Load more comments
    /// - Returns: hasMore, whether there is more
    func loadMoreReply() async throws -> Bool {
        let cursor = replyCursor ?? ""
        do {
            let data = try await apiService?.fetchReplyList(id: postID, cursor: cursor)
            guard let data, let replyList = data.replyList else {
                return false
            }
            let replyEntities = replyList.compactMap { reply in
                return reply.transformToReplyEntity(for: postID)
            }
            MMILog("Moments detail reply load more success count: \(replyEntities.count), hasMore: \(data.hasMore), nextCursor: \(data.nextCursor ?? "nil")")
            if replyEntities.count > 0 {
                postModel?.appendReplyEntities(replyEntities)
            }
            replyCursor = data.nextCursor
            return data.hasMore
        } catch {
            MMELog("Moments detail reply load more error: \(error)")
            throw error
        }
    }

    func cellHeight(cellType: MomentsDetailCellType) -> CGFloat {
        guard let postModel else {
            return 0
        }
        switch cellType {
        case .info:
            return postModel.layout.infoAreaHeight
        case .content:
            return postModel.layout.contentAreaHeight
        case .action:
            return postModel.layout.actionsDetailHeight
        case .likes:
            return postModel.layout.likesHeight
        case .reply:
            return postModel.layout.replyHeight
        }
    }
}
