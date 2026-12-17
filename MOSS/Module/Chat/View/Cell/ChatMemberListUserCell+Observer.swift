//
//  ChatMemberListUserCell+Observer.swift
//  MOSS
//

import MossClientDB
import Foundation
import MossKit

extension ChatMemberListUserCell {
    func addMetadataObserver() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(userMetadataEntityDidUpserted(_:)),
            name: .UserMetadataEntityDidUpserted,
            object: nil
        )
    }

    func removeMetadataObserver() {
        NotificationCenter.default.removeObserver(self, name: .UserMetadataEntityDidUpserted, object: nil)
    }

    @objc
    func userMetadataEntityDidUpserted(_ notification: Notification) {
        guard let pubkey = notification.object as? String else {
            return
        }

        if let model, model.pubkey == pubkey {
            model.updateModel()
            DispatchQueue.asyncMain {
                self.updateUI()
            }
        }

        if let searchModel, searchModel.chatID == pubkey {
            let userEntity = UserMetadataOpr.shared.find(pubkey: pubkey)
            searchModel.updateMetadata(with: userEntity)
            DispatchQueue.asyncMain {
                self.updateUI()
            }
        }
    }
}
