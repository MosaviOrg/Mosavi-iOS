//
//  ContactManager+Observer.swift
//  MOSS
//

extension ContactManager {

    func addObserver() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(contactDidUpserted(_:)),
            name: .ContactDidUpserted,
            object: nil)
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(contactRelationShipDidUpserted(_:)),
            name: .ContactRelationShipDidUpserted,
            object: nil)
        // App language changed, refresh contact(eg. team contact)
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(contactDidUpserted(_:)),
            name: AppLanguageDidChangedNotification,
            object: nil)
    }

    @objc private func contactDidUpserted(_ notification: Notification) {
        refreshContactList()
    }

    @objc private func contactRelationShipDidUpserted(_ notification: Notification) {
        updateNewFriends()
        refreshContactList()
    }
}
