//
//  MomentsService+Relations.swift
//  MOSS
//

import MossClientUI
import MossClientNet

import MossClientDB
import MossKit
import MossNostrKit

extension SettingsEntityName {
    /// Time of the first full update of friend relations
    static var firstUpdateMomentsRelationsTime = registerName("firstUpdateMomentsRelationsTime")
}

extension MomentsService {
    var keyPair: KeyPair? {
        let keyPair = AccountServiceInstance()?.keyPair
        return keyPair
    }

    @MainActor func updateAllRelationsIfNeeded() async throws {
        if !shouldUpdateAllRelations() {
            return
        }
        guard let keyPair else {
            return
        }
        /* loading view */
        guard let topNav else { return }
        var loadingView: MSAlert?
        DispatchQueue.asyncMain {
            let loadingFrom = Responder.topViewController ?? topNav
            loadingView = MSAlert.loadingToast(from: loadingFrom)
            loadingView?.presentAlert()
        }

        /* Perform the full update of friend relations */
        let entities = ContactRelationshipOpr.shared.myContactApplyList()
        let friendList: [MomentsRelations] = filterFriendList(entities)
        let blockedList: [MomentsRelations] = filterBlockedList(entities)

        do {
            let apiService = MossApiService(keyPair: keyPair)
            try await apiService.updateRelations(friendRelations: friendList, blockedRelations: blockedList, action: .upsert)
            /* After a successful update, record the update time */
            try? SettingsOpr.shared.upsert(name: .firstUpdateMomentsRelationsTime, value: Date().currentTimestamp)

            DispatchQueue.asyncMain {
                loadingView?.dismissAlert()
            }
        } catch {
            MMELog("MomentsService updateAllRelationsIfNeeded error: \(error)")
            DispatchQueue.asyncMain {
                loadingView?.dismissAlert()
                error.showApiErrorToast()
            }
            throw error
        }
    }

    func addObserver() {
        NotificationCenter.default.addObserver(self, selector: #selector(contactRelationShipDidUpserted(notification:)), name: .ContactRelationShipDidUpserted, object: nil)
    }

    /// If updateMomentsRelationsTime has a value, no update is needed
    private func shouldUpdateAllRelations() -> Bool {
        let updateTime: Int? = SettingsOpr.shared.findByName(name: .firstUpdateMomentsRelationsTime)
        return updateTime == nil
    }

    private func filterFriendList(_ entities: [ContactRelationshipEntity]) -> [MomentsRelations] {
        // Regardless of blocking, add to this list as long as both are in each other's address book
        var friendList: [MomentsRelations] = []

        entities.forEach {
            if $0.stateTime >= $0.deletedTime {
                let relations = MomentsRelations(
                    pubkey: $0.targetKey,
                    updatedAt: $0.stateTime * 1000  // ms
                )
                friendList.append(relations)
            }
        }

        return friendList
    }

    private func filterBlockedList(_ entities: [ContactRelationshipEntity]) -> [MomentsRelations] {
        // Add to this list whenever the user is blocked
        var blockedList: [MomentsRelations] = []

        let blockedEntities = ContactRelationshipOpr.shared.findBlockedRelations()
        blockedEntities.forEach {
            if $0.blocked == true {
                let relations = MomentsRelations(
                    pubkey: $0.targetKey,
                    updatedAt: $0.blockedTime * 1000  // ms
                )
                blockedList.append(relations)
            }
        }

        return blockedList
    }

    /// After friend relations change, clear the square page cache
    @objc private func contactRelationShipDidUpserted(notification: Notification) {
        clearSquareVC()
    }

    private func clearSquareVC() {
        Self.squareVC = nil
    }
}
