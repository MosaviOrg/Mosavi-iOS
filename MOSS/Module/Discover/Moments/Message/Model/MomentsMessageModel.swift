//
//  MomentsMessageModel.swift
//  MOSS
//

/// Interaction message base model
import MossClientDB
import MossClientUI

class MomentsMessageModel {
    let postID: String
    let pubkey: String

    var content: String = ""
    var mediaList: [MomentsPostMediaItem] = []

    /// Value corresponding to entity.insertedAt
    var insertedAt: Int64 = 0

    var modelID: String {
        return postID
    }

    /// Time of the like or comment
    var interactionDate: Date?
    /// User who liked or commented
    var interactionPubkey: String?

    var interactionDateStr: String? {
        if let interactionDate {
            return TimeTextFormatter.normalTimeText(time: interactionDate)
        }
        return nil
    }

    var userManager: MomentsUserManager? {
        return momentsService?.userManager
    }
    /// Info of the user who liked or commented
    var interactionUserModel: MomentsUserModel? {
        guard let interactionPubkey else { return nil }
        return userManager?.userModel(for: interactionPubkey)
    }

    var cellHeight: CGFloat {
        return 0
    }

    init(postID: String, pubkey: String) {
        self.postID = postID
        self.pubkey = pubkey
    }

    init(post: MomentsPost) {
        self.postID = post.postId
        self.pubkey = post.authorPubkey

        self.content = post.content
        self.mediaList = post.mediaList
    }
}
