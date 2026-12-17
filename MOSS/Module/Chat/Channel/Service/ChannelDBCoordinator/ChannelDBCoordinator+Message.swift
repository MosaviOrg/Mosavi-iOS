//
//  ChannelDBCoordinator+Message.swift
//  MOSS
//

import MossClientDB
import MossClientRelay
import Foundation
import MossKit

extension ChannelDBCoordinator {
    // MARK: - Message Mutation

    /// Insert the local tip message after the current user joins the channel anonymously.
    func appendAnonymousJoinNotification(channelId: String, updatedAt: Int64) throws {
        try appendLocalChannelNotification(
            channelId: channelId,
            notification: .channelPreviewJoinedAnonymouslySelf(info: NotificationMessage.EmptyInfo()),
            createdAt: makeNotificationCreatedAt(updatedAt: updatedAt)
        )
    }

    /// Insert the local tip message after the current user leaves the channel voluntarily.
    func appendMemberLeftNotification(channelId: String, updatedAt: Int64) throws {
        try appendLocalChannelNotification(
            channelId: channelId,
            notification: .channelMemberLeft(info: NotificationMessage.ChannelMemberLeftInfo(username: "")),
            createdAt: makeMemberLeftNotificationCreatedAt(updatedAt: updatedAt)
        )
    }

    /// Insert the local tip message after the current user is removed from the channel.
    func appendMemberRemovedSelfNotification(channelId: String, updatedAt: Int64) throws {
        try appendLocalChannelNotification(
            channelId: channelId,
            notification: .channelMemberRemovedSelf(info: NotificationMessage.EmptyInfo()),
            createdAt: makeNotificationCreatedAt(updatedAt: updatedAt)
        )
    }

    // MARK: - Private

    private func makeNotificationCreatedAt(updatedAt: Int64) -> Int64 {
        // The server's updatedAt is a millisecond timestamp, while local message ordering uses second-level timestamps.
        return updatedAt / 1000 + 2
    }

    private func makeMemberLeftNotificationCreatedAt(updatedAt: Int64) -> Int64 {
        // The leave-channel tip must be ordered 1 second before the member state change time.
        return updatedAt / 1000 - 1
    }

    private func appendLocalChannelNotification(
        channelId: String,
        notification: NotificationMessage,
        createdAt: Int64
    ) throws {
        guard let plaintext = notification.toJsonString() else {
            throw ChannelService.ChannelServiceError.invalidInput
        }

        try MessageOpr.shared.insert(
            chatId: channelId,
            plaintext: plaintext,
            // Local channel notifications use the relay server public key as the author, the same configured value as the call message server public key
            author: RelayEnvironment.voiceCallMsgServerPubkey,
            recipient: channelId,
            createdAt: createdAt,
            kind: .channelMessage,
            type: .notification,
            isUpdateChat: true
        )
    }
}
