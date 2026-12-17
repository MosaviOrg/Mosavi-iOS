//
//  ContactProfileViewController+Relationship.swift
//  MOSS
//

import MossClientNet
import MossClientCore

import MossClientDB

extension ContactProfileViewController {
    func updateRelationship() {
        guard !isSelf, let entity = ContactRelationshipOpr.shared.findRelationShip(to: pubkey) else {
            return
        }
        Task {
            await upsertRelationship(entity: entity)
            await deleteRelationship(entity: entity)
        }
    }

    /// Adds the list entry to the server
    private func upsertRelationship(entity: ContactRelationshipEntity) async {
        // I accepted their request, or I sent a request
        var friendData: [MomentsRelations] = []
        if entity.stateTime >= entity.deletedTime {
            let data = MomentsRelations(pubkey: entity.targetKey, updatedAt: entity.stateTime * 1000)
            friendData.append(data)
        }

        // I blocked them
        var blockedData: [MomentsRelations] = []
        if entity.blocked == true {
            let data = MomentsRelations(pubkey: entity.targetKey, updatedAt: entity.blockedTime * 1000)
            blockedData.append(data)
        }

        if friendData.isEmpty && blockedData.isEmpty {
            return  // No data to update
        }

        guard let keyPair = AccountServiceInstance()?.keyPair else {
            return
        }
        do {
            let apiService = MossApiService(keyPair: keyPair)
            try await apiService.updateRelations(friendRelations: friendData, blockedRelations: blockedData, action: .upsert)
        } catch {
            MSLogger.error("ContactProfileViewController upsertRelationship error: \(error)", category: .moments)
        }
    }

    /// Removes the list entry from the server
    private func deleteRelationship(entity: ContactRelationshipEntity) async {
        // I removed the friendship
        var friendData: [MomentsRelations] = []
        if entity.deleted == true {
            let data = MomentsRelations(pubkey: entity.targetKey, updatedAt: entity.deletedTime * 1000)
            friendData.append(data)
        }

        // I unblocked them
        var blockedData: [MomentsRelations] = []
        if entity.blocked == false {
            // When Android unblocks, blockTime in the contact event is set to 0, so the current time must be used when reporting
            let unBlockedTime = entity.blockedTime > 0 ? entity.blockedTime : Int64(Date().currentTimestamp)
            let data = MomentsRelations(pubkey: entity.targetKey, updatedAt: unBlockedTime * 1000)
            blockedData.append(data)
        }
        if friendData.isEmpty && blockedData.isEmpty {
            return  // No data to update
        }

        guard let keyPair = AccountServiceInstance()?.keyPair else {
            return
        }
        do {
            let apiService = MossApiService(keyPair: keyPair)
            try await apiService.updateRelations(friendRelations: friendData, blockedRelations: blockedData, action: .delete)
        } catch {
            MSLogger.error("ContactProfileViewController deleteRelationship error: \(error)", category: .moments)
        }
    }
}
