//
//  GroupService.swift
//  MOSS
//

import MossClientNet

import MossClientDB
import MossClientRelay
import Foundation
import MossNostrKit

var groupApiService: MossApiService? {
    return groupService?.apiService
}

/// Group management, with the same lifecycle as ChatService
class GroupService {
    let keypair: KeyPair
    let userMetadata: UserMetadata?
    let apiService: MossApiService
    /// Subscription handling of group chat related data
    let subscriber: GroupChatSubscriber
    /// Coordinates group APIs and DB data
    let dbCoordinator: GroupChatDBCoordinator

    init(keyPair: KeyPair, userMetadata: UserMetadata? = nil) {
        self.keypair = keyPair
        self.userMetadata = userMetadata
        self.apiService = MossApiService(keyPair: keypair)
        let dbCoordinator = GroupChatDBCoordinator(keyPair: keyPair)
        self.dbCoordinator = dbCoordinator
        self.subscriber = GroupChatSubscriber(keyPair: keyPair, dbCoordinator: dbCoordinator)
    }

    deinit {
        ChatILog("GroupService deinit")
    }

    var userName: String {
        return userMetadata?.userName ?? NostrUtils.shortenPubkey(keypair.publicKeyHex)
    }

    var groupMemberOpr: GroupMemberOpr { GroupMemberOpr.shared }
    var userMetadataOpr: UserMetadataOpr { UserMetadataOpr.shared }

    func publishEvents(_ events: [NostrEvent]) {
        for event in events {
            RelayEventPublisher.shared.send(event, from: .groupService)
        }
    }
}
