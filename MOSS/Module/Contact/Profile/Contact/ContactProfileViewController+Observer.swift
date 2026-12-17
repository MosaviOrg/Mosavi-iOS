//
//  ContactProfileViewController+Observer.swift
//  MOSS
//

import MossClientDB

extension ContactProfileViewController {
    func addObserver() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(userEntityDidUpserted(notification:)),
            name: .UserMetadataEntityDidUpserted,
            object: nil)
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(contactRelationShipDidUpserted(notification:)),
            name: .ContactRelationShipDidUpserted,
            object: nil)
    }

    @objc private func userEntityDidUpserted(notification: Notification) {
        guard let object = notification.object as? String,
           object == pubkey else {
            return
        }
        if let userEntity = UserMetadataOpr.shared.find(pubkey: object) {
            DispatchQueue.asyncMain { [weak self] in
                self?.userEntity = userEntity
                self?.tableView.reloadData()
            }
        }
    }

    @objc private func contactRelationShipDidUpserted(notification: Notification) {
        guard let object = notification.object as? String,
           object == pubkey else {
            return
        }
        reloadData()
    }
}
