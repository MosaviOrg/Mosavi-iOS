//
//  ChannelChatSubscriber+Additions.swift
//  MOSS
//

import MossClientNet

import Foundation
import MossClientRelay

extension ChannelChatSubscriber {
    /// After newly joining a channel, backfill recent channel messages and reuse the message event pipeline to persist them.
    func fetchHistoryMessages(channelId: String) async {
        do {
            let limit = 20
            let params = ChatMessageHistoryRequestParams(
                since: Int64(Date().currentTimeMillis - 10000),
                chatId: channelId,
                direction: .after,
                pageSize: limit
            )
            let response = try await MossApiService(keyPair: userKeyPair).chatMessageHistory(params: params)

            for event in response.events.reversed() {
                RelayEventPublisher.shared.send(event.convertToSubEvent(), from: .channelService)
            }
        } catch {
            Self.logError("Failed to fetch channel history messages: \(channelId), error: \(error)")
        }
    }
}
