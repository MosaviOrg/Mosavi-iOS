//
//  ContactManager.swift
//  MOSS
//

import MossClientDB
import Foundation
import OrderedCollections
import MossNostrKit

extension SettingsEntityName {
    /// Current user's last time of entering the NewFriend page
    /// Used for the NewFriend cell red dot
    static var lastNewFriendEnterTime = registerName("lastNewFriendEnterTime")
}

class ContactManager {
    weak var vc: ContactRootViewController?

    let keyPair: KeyPair
    init(keyPair: KeyPair) {
        self.keyPair = keyPair
        updateNewFriends()
        refreshContactList()
        addObserver()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    // MARK: - NewFriends

    private let queue = DispatchQueue(label: "com.moss.contactManager", qos: .default)
    func updateNewFriends() {
        var lastNewFriendEnterTime: Int = 0
        if let savedEnterTime: Int = SettingsOpr.shared.findByName(name: .lastNewFriendEnterTime) {
            lastNewFriendEnterTime = savedEnterTime
        } else {
            // No save data, update with current time
            lastNewFriendEnterTime = Date().currentTimestamp
            try? SettingsOpr.shared.upsert(name: .lastNewFriendEnterTime, value: Date().currentTimestamp)
        }
        let list = ContactRelationshipOpr.shared.applyList()
        var count = 0
        list.forEach { entity in
            if entity.direction == .fromOther && entity.createdAt > lastNewFriendEnterTime {
                count += 1
            }
        }
        if var service = ContactServiceInstance() {
            service.newFriendBadgeCount = count
        }
        postNewFriendsNotification(count: count)
    }

    private func postNewFriendsNotification(count: Int) {
        let userInfo = ["new_friends_count": count]
        NotificationCenter.default.post(name: .newFriendsDidUpdated, object: nil, userInfo: userInfo)
    }

    // MARK: - Data

    var fixedCellTypes: [ContactTabCellType] {
        return [
            .search,
            .newFriends,
            .groupChats,
            .channelChats,
            .block
        ]
    }

    var contactData: OrderedDictionary<Character, [ContactEntity]> = [:]
    var noLatinData: [ContactEntity] = []
    var teamEntity: ServerMetadataEntity?

    func refreshContactList() {
        queue.async { [weak self] in
            guard let self else { return }
            var groupedContacts: [Character: [ContactEntity]] = [:]
            var noLatinContacts: [ContactEntity] = []
            let list = ContactOpr.shared.list()
            list.forEach { entity in
                if let firstLatin = entity.nameLatin?.first, firstLatin.isLetter {
                    groupedContacts[firstLatin, default: []].append(entity)
                } else {
                    noLatinContacts.append(entity)
                }
            }
            // Add team contact
            let appLanguage = SettingsServiceInstance.appLanguage
            if let teamContact = ServerMetadataOpr.shared.findTeamAsContact(lang: appLanguage) {
                teamEntity = ServerMetadataOpr.shared.find(id: teamContact.pubkey, lang: appLanguage)
                if let firstLatin = teamContact.nameLatin?.first, firstLatin.isLetter {
                    groupedContacts[firstLatin, default: []].append(teamContact)
                } else {
                    noLatinContacts.append(teamContact)
                }
            }
            // sort in every value array
            for (key, var value) in groupedContacts {
                value.sort { ($0.nameLatin ?? "") < ($1.nameLatin ?? "") }
                groupedContacts[key] = value
            }

            // sort data key
            var latinContacts = OrderedDictionary(uniqueKeysWithValues: groupedContacts)
            latinContacts.sort { $0.key < $1.key }
            noLatinContacts.sort { ($0.nameLatin ?? "") < ($1.nameLatin ?? "") }

            DispatchQueue.asyncMain { [weak self] in
                guard let self else { return }
                self.contactData = latinContacts
                self.noLatinData = noLatinContacts
                self.vc?.reloadData()
            }
        }
    }
}
