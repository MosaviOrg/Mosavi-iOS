//
//  ContactService.swift
//  MOSS
//

import MossClientUI
import MossClientCore
import MossClientNet

import MossClientDB
import MossClientRelay
import Foundation
import MossKit
import MossNostrKit
import MossNostrKitRelay

class ContactService: MSService {

    var _newFriendBadgeCount: Int = 0

    var topNavigationController: UINavigationController? {
        return Responder.topNavigationController
    }

    private var getProfile: GetProfile?
    func searchAndPushProfile(
        pubkey: String,
        navigation: UINavigationController? = nil,
        completion: ((Bool) -> Void)? = nil
    ) {
        guard let navigation = navigation ?? topNavigationController else {
            return
        }
        let loadingFrom = Responder.topViewController ?? navigation
        let loadingView = MSAlert.loadingToast(from: loadingFrom)
        loadingView.presentAlert()
        getProfile = GetProfile()
        getProfile?.search(pubkey: pubkey, completion: { [weak self] result in
            DispatchQueue.asyncMain {
                loadingView.dismissAlert()
                self?.getProfile = nil
                switch result {
                case .success(let entity):
                    if let entity {
                        self?.pushProfile(userEntity: entity, navigation: navigation, completion: {
                            completion?(true)
                        })
                    } else {
                        self?.pushProfile(pubkey: pubkey, navigation: navigation, completion: {
                            completion?(true)
                        })
                        MSLogger.info("ContactService getProfile empty", category: .contact)
                    }
                case .failure(let error):
                    self?.showUserNotFoundAlert()
                    completion?(false)
                    MSLogger.error("ContactService getProfile error: \(error)", category: .contact)
                }
            }
        })
    }

    func sendContactApply(pubkey: String, completion: ((Bool) -> Void)? = nil) {
        guard let keyPair = AccountServiceInstance()?.keyPair else { return }
        guard let topNavigationController else { return }
        let loadingFrom = Responder.topViewController ?? topNavigationController
        let loadingView = MSAlert.loadingToast(from: loadingFrom)
        loadingView.presentAlert()
        Task {
            var result: Bool?
            result = try? await Self.sendRelationship(
                recipient: pubkey,
                operation: .updateState(.apply, text: nil),
                keyPair: keyPair
            ).success
            if result == true {
                let extAttr = SendChatExtAttr(keyPair: keyPair)
                result = try? await extAttr.sendEventAsync(recipient: pubkey, chatting: true).success
            }
            // Delay because event handler is async operation
            let isSuccess = result == true
            // Sleep 0.5s
            try? await Task.sleep(nanoseconds: 500_000_000)

            await MainActor.run {
                loadingView.dismissAlert()
                completion?(isSuccess)
            }
        }
    }

    func pushProfile(
        userEntity: UserMetadataEntity,
        navigation: UINavigationController? = nil,
        completion: @escaping (() -> Void)
    ) {
        guard let navigation = navigation ?? topNavigationController else { return }
        let profileVC = ContactProfileViewController(with: userEntity)
        navigation.pushViewController(profileVC, animated: true, completion: completion)
    }

    func clearNewFriendBadge() {
        self.newFriendBadgeCount = 0
        NotificationCenter.default.post(name: .newFriendsDidUpdated, object: nil, userInfo: ["new_friends_count": 0])
    }

    // MARK: - Private

    private func pushProfile(
        pubkey: String,
        navigation: UINavigationController? = nil,
        completion: @escaping (() -> Void)
    ) {
        guard let navigation = navigation ?? topNavigationController else { return }
        let profileVC = ContactProfileViewController(with: pubkey)
        navigation.pushViewController(profileVC, animated: true, completion: completion)
    }

    private func showUserNotFoundAlert() {
        guard let topNavigationController else { return }
        MSAlert.showToast(from: topNavigationController, title: "add_contacts_user_not_found".localized)
    }
}

// MARK: - Relationship

extension ContactService {
    enum RelationshipOperation {
        case updateState(ContactRelationshipContent.State, text: String?)
        case delete(Bool)
        case block(Bool)
    }

    @discardableResult
    static func sendRelationship(
        recipient: String,
        operation: RelationshipOperation,
        keyPair: KeyPair
    ) async throws -> RelaySendEvent {
        let timestamp = Int64(Date().currentTimestamp)
        let sender = SendContactRelationship(keyPair: keyPair)
        let result: RelaySendEvent

        switch operation {
        case .updateState(let state, let text):
            result = try await sender.sendEventAsync(
                recipient: recipient,
                state: state,
                text: text,
                timestamp: timestamp
            )
        case .delete(let deleted):
            result = try await sender.sendEventAsync(
                recipient: recipient,
                deleted: deleted,
                timestamp: timestamp
            )
        case .block(let blocked):
            result = try await sender.sendEventAsync(
                recipient: recipient,
                blocked: blocked,
                timestamp: timestamp
            )
        }

        await updateMomentsRelationship(
            recipient: recipient,
            operation: operation,
            timestamp: timestamp,
            keyPair: keyPair
        )
        return result
    }

    private static func updateMomentsRelationship(
        recipient: String,
        operation: RelationshipOperation,
        timestamp: Int64,
        keyPair: KeyPair
    ) async {
        let data = MomentsRelations(pubkey: recipient, updatedAt: timestamp * 1000)
        let apiService = MossApiService(keyPair: keyPair)

        do {
            switch operation {
            case .updateState:
                try await apiService.updateRelations(friendRelations: [data], action: .upsert)
            case .delete(let deleted):
                guard deleted else { return }
                try await apiService.updateRelations(friendRelations: [data], action: .delete)
            case .block(let blocked):
                let action: MomentsRelationsAction = blocked ? .upsert : .delete
                try await apiService.updateRelations(blockedRelations: [data], action: action)
            }
        } catch {
            MSLogger.error(
                "ContactService updateMomentsRelationship error: \(error)",
                category: .contact
            )
        }
    }
}
