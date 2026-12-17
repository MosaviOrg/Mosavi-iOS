//
//  MomentsUserModel.swift
//  MOSS
//

import MossClientNet
import MossClientDB
import MossClientRelay
import MossNostrKit

class MomentsUserModel {
    /// Character truncation
    static let maxShortenNameLength = 20
    private var delegates = NSHashTable<AnyObject>.weakObjects()

    let pubkey: String
    /// User original display name
    private var name: String?

    /// User alias name by self
    private var userAlias: String?

    private(set) var avatarURL: URL?

    var userName: String {
        if let userAlias, userAlias.count > 0 {
            return userAlias
        } else if let name, name.count > 0 {
            return name
        } else {
            return NostrUtils.shortenPubkey(pubkey)
        }
    }

    /// Character truncation; the excess is replaced with ...
    var shortenUserName: String {
        if userName.count > MomentsUserModel.maxShortenNameLength {
            let index = userName.index(userName.startIndex, offsetBy: MomentsUserModel.maxShortenNameLength)
            return String(userName[..<index]) + "..."
        } else {
            return userName
        }
    }

    init(pubkey: String) {
        self.pubkey = pubkey
        updateModel()
        addObserver()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    func addDelegate(_ delegate: MomentsUserModelDelegate) {
        delegates.add(delegate)
    }

    func removeDelegate(_ delegate: MomentsUserModelDelegate) {
        delegates.remove(delegate)
    }

    private func updateModel() {
        let userEntity = UserMetadataOpr.shared.find(pubkey: pubkey)
        self.name = userEntity?.userName
        self.userAlias = userEntity?.userAlias
        self.avatarURL = userEntity?.pictureURL

        metadataFetchQueue.add(pubkey: pubkey, lastFetchAt: userEntity?.lastFetchAt)
    }

    private func addObserver() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(userMetadataEntityDidUpserted(_:)),
            name: .UserMetadataEntityDidUpserted,
            object: nil
        )
    }

    @objc private func userMetadataEntityDidUpserted(_ notification: Notification) {
        guard let updatedPubkey = notification.object as? String else {
            return
        }
        if updatedPubkey == pubkey {
            updateModel()
            notifyDelegates()
        }
    }

    private func notifyDelegates() {
        for delegate in delegates.allObjects {
            if let delegate = delegate as? MomentsUserModelDelegate {
                // Call the delegate's method
                delegate.didUpdateUserModel()
            }
        }
    }
}

protocol MomentsUserModelDelegate: AnyObject {
    func didUpdateUserModel()
}
