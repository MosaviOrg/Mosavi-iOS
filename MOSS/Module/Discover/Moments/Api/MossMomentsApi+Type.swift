//
//  MossMomentsApi+Type.swift
//  MOSS
//

extension MossMomentsApi {
    enum ApiType {
        /// Get privacy settings
        case privacySettings(pubkey: String)
        /// Update privacy settings
        case updatePrivacySettings(params: MomentsPrivacySettingsParams)
        /// Publish a post
        case publishPost(params: MomentsEventParams)
        /// Delete a post
        case deletePost(postID: String)
        /// Square post list
        case squarePostList(params: MomentsListParams)
        /// Friends' post list
        case userPostList(pubkey: String, params: MomentsListParams)
        /// Post detail
        case postDetail(postID: String)
        /// Moments preview
        case momentsPreview(pubkey: String)

        // MARK: Interaction

        /// Like a post
        case likePost(postID: String, params: MomentsEventParams)
        /// Unlike a post
        case unlikePost(postID: String, likeID: String)
        /// Reply to a post
        case replyPost(postID: String, replyID: String? = nil, params: MomentsEventParams)
        /// Delete a reply
        case deleteReply(postID: String, replyID: String)
        /// Comment list
        case replyList(postID: String, params: MomentsListParams)
    }
}
