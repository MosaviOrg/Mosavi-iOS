//
//  GroupService+Admin.swift
//  MOSS
//

import MossNostrKit

extension GroupService {

    /// Add admins to a group
    /// - Parameters:
    ///   - id: group id
    ///   - pubkeys: admin public keys
    func addAmin(id: String, admins pubkeys: [String]) async throws {
        /* event */
        var eventList: [String] = []
        var nostrEvents: [NostrEvent] = []
        let genkey = try GroupHelper.getNewestGenkey(id)
        let addedAdminEvent = try createAddedAdminMsgEvent(
            groupId: id,
            genkey: genkey,
            adminPubkeys: pubkeys
        )
        nostrEvents.append(addedAdminEvent)
        if let eventString = addedAdminEvent.toJsonString() {
            eventList.append(eventString)
        }

        /* params */
        let groupVersionNumber = GroupHelper.groupVersionNumber(for: id)
        let params = GroupChatUpdateAdminRequestParams(
            versionNumber: groupVersionNumber,
            adminList: pubkeys,
            eventList: eventList
        )

        let response = try await addGroupAdminsApi(groupId: id, params: params)

        try dbCoordinator.handleAdminUpdated(
            groupId: id,
            versionNumber: response.versionNumber,
            addedAdminList: response.adminList
        )
        publishEvents(nostrEvents)
    }

    /// Remove an admin from a group
    /// - Parameters:
    ///   - id: group id
    ///   - pubkey: admin public key
    func removeAdmin(id: String, admin pubkey: String) async throws {
        /* event */
        var eventList: [String] = []
        var nostrEvents: [NostrEvent] = []
        let genkey = try GroupHelper.getNewestGenkey(id)
        let removedAdminEvent = try createRemovedAdminMsgEvent(
            groupId: id,
            genkey: genkey,
            adminPubkeys: [pubkey]
        )
        nostrEvents.append(removedAdminEvent)
        if let eventString = removedAdminEvent.toJsonString() {
            eventList.append(eventString)
        }
        /* params */
        let groupVersionNumber = GroupHelper.groupVersionNumber(for: id)
        let params = GroupChatUpdateAdminRequestParams(
            versionNumber: groupVersionNumber,
            adminList: [pubkey],
            eventList: eventList
        )
        let response = try await removeGroupAdminsApi(groupId: id, params: params)

        try dbCoordinator.handleAdminUpdated(
            groupId: id,
            versionNumber: response.versionNumber,
            removedAdminList: response.adminList
        )
        publishEvents(nostrEvents)
    }
}
