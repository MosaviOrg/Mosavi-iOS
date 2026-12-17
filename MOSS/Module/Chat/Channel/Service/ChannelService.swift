//
//  ChannelService.swift
//  MOSS
//

import MossClientNet

import Foundation
import MossKit
import MossNostrKit

/// Channel management; its lifecycle follows ChatService
class ChannelService {
    enum ChannelServiceError: LocalizedError {
        case invalidInput
        case channelNotFound

        var errorDescription: String? {
            switch self {
            case .invalidInput:
                return "Channel name cannot be empty"
            case .channelNotFound:
                return "Channel does not exist"
            }
        }
    }

    let keypair: KeyPair
    let userMetadata: UserMetadata?
    /// Shared by all channel APIs to avoid repeated initialization
    lazy var apiService = MossApiService(keyPair: keypair)
    /// Coordinates channel API data with the DB
    let dbCoordinator: ChannelDBCoordinator
    /// Subscribes to and handles channel ws pushes
    let subscriber: ChannelChatSubscriber
    /// Aggregate cleanup of the channel's server-side unread fallback value, to avoid repeated DB writes during display refresh.
    let unreadFallbackCleanupDebouncer = Debouncer(interval: 0.5)
    let unreadFallbackCleanupQueue = DispatchQueue(label: "com.moss.channelUnreadFallbackCleanup")
    var unreadFallbackCleanupSnapshots: [String: UnreadFallbackCleanupSnapshot] = [:]

    /// Channel message pages still considered on display; used to fall back from a presented sub-flow to the Chat root page when blacklisted.
    static weak var activeChannelMessageViewController: ChatMessageChannelViewController?

    init(keyPair: KeyPair, userMetadata: UserMetadata? = nil) {
        self.keypair = keyPair
        self.userMetadata = userMetadata
        let dbCoordinator = ChannelDBCoordinator(keyPair: keyPair)
        self.dbCoordinator = dbCoordinator
        self.subscriber = ChannelChatSubscriber(keyPair: keyPair, dbCoordinator: dbCoordinator)
    }

    deinit {
        ChatILog("ChannelService deinit")
        unreadFallbackCleanupDebouncer.cancel()
    }
}
