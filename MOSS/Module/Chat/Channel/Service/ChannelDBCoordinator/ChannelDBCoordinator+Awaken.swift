//
//  ChannelDBCoordinator+Awaken.swift
//  MOSS
//

import MossClientDB
import MossClientRelay

extension ChannelDBCoordinator {

    /// Persist the data returned by the my-channels list API
    func upsertMyChannelList(_ data: ChannelMyListResponseData) throws {
        // The metadataList and memberList of the my-channel-list response are independent paginated results and must be handled separately.
        try upsertMyChannelMetadataList(data.metadataList)
        try upsertMemberList(data.memberList)
        try restoreChannelSessionsIfNeeded(data.memberList)
    }

    // MARK: - Private

    private func upsertMyChannelMetadataList(_ metadataList: [ChannelApiMetadata]) throws {
        for metadata in metadataList {
            // The metadataList of the my-channel-list response only carries channel metadata deltas; member state is handled by memberList.
            try upsertChannelMetadata(metadata)
        }
    }

    /// When foreground/background sync finds the current user has rejoined the channel, restore the conversation that was closed by the left-channel state.
    private func restoreChannelSessionsIfNeeded(_ memberList: [ChannelApiMember]) throws {
        for member in memberList where member.pubkey == userKeyPair.publicKeyHex && member.normalizedState == .joined {
            guard ChatOpr.shared.find(id: member.channelId)?.chatting != true else {
                continue
            }

            try ChatOpr.shared.upsert(
                id: member.channelId,
                type: .channel,
                chatting: true,
                isNotify: true
            )

            let chatExtAttrSender = SendChatExtAttr(keyPair: userKeyPair)
            chatExtAttrSender.sendEvent(
                recipient: member.channelId,
                chatting: true
            )
        }
    }
}
