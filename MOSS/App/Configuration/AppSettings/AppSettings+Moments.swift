//
//  AppSettings+Moments.swift
//  MOSS
//

extension AppSettings {
    struct Moments {
        /// Moments square page cache time, in seconds
        static var squarePageCacheDuration: Int {
            return remoteConfig(.moments).value("square_page_cache_duration") ?? 180
        }
        /// Moments image size limit, in MB
        static var maxMbOfImage: Int {
            return remoteConfig(.moments).value("max_mb_of_image") ?? 50
        }
        /// Moments video size limit, in MB
        static var maxMbOfVideo: Int {
            return remoteConfig(.moments).value("max_mb_of_video") ?? 50
        }
        /// Maximum number of text lines of a Moment in the list
        static var maxNumberOfLines: Int {
            return remoteConfig(.moments).value("max_number_of_lines") ?? 10
        }
        /// Maximum post length, in bytes
        static var maxBytesOfPostText: Int {
            return remoteConfig(.moments).value("max_bytes_of_post_text") ?? 16000
        }
        /// Maximum number of posts being published locally
        static var limitOfLocalPosts: Int {
            return remoteConfig(.moments).value("limit_of_local_posts") ?? 5
        }
        /// Maximum comment length, in bytes
        static var maxBytesOfCommentText: Int {
            return remoteConfig(.moments).value("max_bytes_of_comment_text") ?? 3000
        }
        /// Maximum number of visible comments in the feed list
        static var maxVisibleReplies: Int {
            return remoteConfig(.moments).value("max_visible_replies") ?? 100
        }
        /// Maximum number of comment lines in the list
        static var maxNumberOfReplyLine: Int {
            return remoteConfig(.moments).value("max_number_of_reply_line") ?? 4
        }
        /// Maximum number of likes shown in the feed list
        static var maxVisibleLikes: Int {
            return remoteConfig(.moments).value("max_visible_likes") ?? 20
        }
        /// Maximum number of posts in the square list; no more can be loaded beyond it
        static var maxNumberOfMomentsPost: Int {
            return remoteConfig(.moments).value("max_number_of_moments_post") ?? 600
        }
    }
}
