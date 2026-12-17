//
//  MomentsPublishDefines.swift
//  MOSS
//

import MossClientDB

let PublishMaximumSelectedPhotoCount = 9
let PublishMaximumSelectedVideoCount = 1

enum MomentsPublishError: Error {
    case taskCancelled
    case localAssetEmpty
    case compressFileEmpty
    case uploadFileEmpty
    case uploadFailed
    case unsupportedMedia
    case jsonEncodingFailed
}

enum MomentsLocalPostUserInfoKey {
    static let localPostID = "localPostID"
    static let postID = "postID"
}

extension Notification.Name {
    /// Notification for a new local post created
    /// - notification object is ``LocalPostEntity`` id
    /// - Note: The ``LocalPostEntity`` already inserted into database
    static let momentsLocalPostDidCreate = Notification.Name("MomentsLocalPostDidCreate")

    /// Notification for a local post deleted
    /// - notification object is ``LocalPostEntity`` id
    /// - Note: The ``LocalPostEntity`` already deleted from database
    static let momentsLocalPostDidDelete = Notification.Name("MomentsLocalPostDidDelete")

    /// Notification for a local post did update, such as be failed / be retried...
    /// - notification object is ``LocalPostEntity`` id, userInfo contains the following keys:
    /// - Note: The ``LocalPostEntity`` already updated in database
    static let momentsLocalPostDidUpdate = Notification.Name("momentsLocalPostDidUpdate")

    /// Notification for a local post publish success
    /// - notification object is ``LocalPostEntity`` id, userInfo contains the following keys:
    ///     - `localPostID`: The ID of the local post that was published
    ///     - `postID`: The ID of the published post
    /// - Note: The ``LocalPostEntity`` already deleted in database
    static let momentsLocalPostDidPublish = Notification.Name("MomentsLocalPostDidPublish")
}
