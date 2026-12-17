//
//  AppSettings+Chat.swift
//  MOSS
//

extension AppSettings {
    struct Chat {
        // MARK: - Message Limits

        /// Maximum bytes of a text message
        static var maxBytesOfMsgText: Int {
            return remoteConfig(.chat).value("max_bytes_of_msg_text") ?? 16000
        }
        /// max_mb_of_msg_image maximum MB of an image message
        static var maxMbOfMsgImage: Int {
            return remoteConfig(.chat).value("max_mb_of_msg_image") ?? 50
        }
        /// max_mb_of_msg_video maximum MB of a video message
        static var maxMbOfMsgVideo: Int {
            return remoteConfig(.chat).value("max_mb_of_msg_video") ?? 50
        }
        /// max_mb_of_msg_file maximum MB of a file message
        static var maxMbOfMsgFile: Int {
            return remoteConfig(.chat).value("max_mb_of_msg_file") ?? 50
        }

        // MARK: - Notification

        /// Number of characters to truncate notification content to
        static var notificationContentLimit: Int {
            return remoteConfig(.chat).value("notification_content_limit") ?? 30
        }

        // MARK: - Text Display

        /// Number of lines beyond which a text message is collapsed
        static var maxFoldedTextLines: Int {
            return remoteConfig(.chat).value("max_folded_text_lines") ?? 10
        }
        /// Maximum number of lines of a collapsed text message
        static var maxDisplayedTextLines: Int {
            return remoteConfig(.chat).value("max_displayed_text_lines") ?? 10
        }

        // MARK: - Media & Share

        /// Images/videos smaller than this size (KB) are uploaded directly without compression
        static var mediaCompressThreshold: Int {
            return remoteConfig(.chat).value("media_compress_threshold") ?? 100
        }
        /// Maximum total number of files when sharing
        static var maxNumberOfSharedFiles: Int {
            return remoteConfig(.chat).value("max_number_of_shared_files") ?? 9
        }
        /// Maximum number of chats when sharing
        static var maxNumberOfSharedChats: Int {
            return remoteConfig(.chat).value("max_number_of_shared_chats") ?? 9
        }
        /// Share domain pool (delivered uniformly)
        /// - Note: Generic key shared by all sharing scenarios.
        static var shareLinkDomains: [String] {
            let domains: [String]? = remoteConfig(.chat).value("share_link_domains")
            let normalized = domains?.filter { !$0.isEmpty } ?? []
            if !normalized.isEmpty {
                return normalized
            }
            return []
        }

        // MARK: - Burn After Read

        /// Re-edit allowed time after recall (in seconds)
        static var delayReeditDuration: Int {
            return remoteConfig(.chat).value("delay_reedit_duration") ?? 180
        }
        /// Burn-after-reading messages: maximum relay deletion time, default 30 days, in seconds
        static var maxBARMessageExpiredTime: Int {
            return remoteConfig(.chat).value("max_BAR_message_expired_time") ?? 30 * 24 * 3600
        }
        /// Whether forwarding BAR messages is allowed; false by default
        static var enableBARMessageForward: Bool {
            return remoteConfig(.chat).value("enable_bar_message_forward") ?? false
        }

        // MARK: - Member Operation

        /// Maximum number of members per batch operation; used for client-side pre-checks on batch APIs such as adding members.
        static var batchMemberMaxCount: Int {
            return remoteConfig(.chat).value("batch_member_max_count") ?? 50
        }

        // MARK: - Team

        /// Team account message polling interval, in minutes
        static var teamMsgPollingFrequency: Int {
            return remoteConfig(.chat).value("team_msg_polling_frequency") ?? 10
        }

        // MARK: - Group

        /// Maximum number of group members
        static var maxGroupMemberCount: Int {
            return remoteConfig(.chat).value("max_group_member_count") ?? 1000
        }
        /// Maximum number of group admins
        static var groupAdminMaxCount: Int {
            return remoteConfig(.chat).value("group_admin_max_count") ?? 3
        }

        // MARK: - Channel

        /// Maximum number of channel members
        static var maxChannelMemberCount: Int {
            return remoteConfig(.chat).value("max_channel_member_count") ?? 1000
        }
        /// Maximum number of channel admins
        static var channelAdminMaxCount: Int {
            return remoteConfig(.chat).value("channel_admin_max_count") ?? 10
        }

        // MARK: - Relay Fetch

        /// The chat list is split into groups of ``BatchChatFetchLimit``; messages are fetched from the relay in parallel and grouped by chatId
        /// The API supports 40 filters; each chat has 2-3 filters
        /// 13 chats per group, i.e. 26-39 filters
        static var batchChatFetchLimit: Int {
            return remoteConfig(.chat).value("batch_chat_fetch_limit") ?? 13
        }

        /// Maximum concurrency of grouped chat message fetching
        static var batchChatFetchConcurrentCount: Int {
            let count: Int = remoteConfig(.chat).value("batch_chat_fetch_concurrent_count") ?? 5
            return max(count, 1)
        }
    }
}
