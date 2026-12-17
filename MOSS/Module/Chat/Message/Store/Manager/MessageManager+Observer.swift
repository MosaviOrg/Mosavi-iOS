//
//  MessageManager+Observer.swift
//  MOSS
//

import MossClientDB
import OrderedCollections
import MossKit

extension MessageManager {
    internal func addObserver() {
        NotificationCenter.default.addObserver(self, selector: #selector(userMetadataEntityDidUpserted(_:)), name: .UserMetadataEntityDidUpserted, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(messageDidSend(_:)), name: .chatMessageDidSend, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(messageDidUpdated(_:)), name: .MessageDidUpdated, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(messageDidDeleted(_:)), name: .MessageDidDeleted, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(chatDidClearHistory(_:)), name: .chatDidClearHistory, object: nil)
    }

    @objc private func userMetadataEntityDidUpserted(_ notification: Notification) {
        guard let pubkey = notification.object as? String else {
            return
        }
        queue.async { [weak self] in
            guard let self else { return }
            let _data = data
            _data.forEach { model in
                var updated = false
                if model.userModel.pubkey == pubkey {
                    model.updateUserModel()
                    updated = true
                }
                // Update embedded user info
                if model.innerPubkey == pubkey {
                    model.updateInnerUser()
                    updated = true
                }
                if updated {
                    model.notifyModelUpdated()
                }
            }
        }
    }

    @objc private func messageDidSend(_ notification: Notification) {
        guard let messageID = notification.object as? String,
              let entity = MessageOpr.shared.find(id: messageID) else {
            return
        }
        queue.async { [weak self] in
            guard let self else { return }
            // find msg model
            let _data = data
            let findModel = _data.first { model in
                return model.messageID == entity.id
            }

            if let findModel {
                ChatILog("MessageManager messageDidSend entityId:\(entity.id) find")
                findModel.updateWithEntity(entity: entity)
                findModel.notifyModelSent()
            } else {
                ChatILog("MessageManager messageDidSend entityId:\(entity.id) not found in data")
            }
        }
    }

    @objc private func messageDidUpdated(_ notification: Notification) {
        guard let messageID = notification.object as? String,
              let entity = MessageOpr.shared.find(id: messageID) else {
            return
        }
        let userInfo = notification.userInfo
        let isRecall = userInfo?["is_recall"] as? Bool

        if isRecall == true {
            messageDidRecalled(entity: entity)
        } else {
            messageDidUpdated(entity: entity)
        }
    }

    @objc private func messageDidDeleted(_ notification: Notification) {
        guard let messageID = notification.object as? String else {
            return
        }
        // The deleted message may be a temporary message whose database record is already removed, so the MessageEntity may not be found
        messageDidDeleted(messageID: messageID)
    }

    @objc private func chatDidClearHistory(_ notification: Notification) {
        guard let id = notification.object as? String, id == chatId else {
            return
        }
        queue.async { [weak self] in
            guard let self else { return }
            ChatILog("MessageManager chatDidClearHistory chatId: \(id)")
            safeSetData(models: [])

            DispatchQueue.asyncMain { [weak self] in
                guard let self else { return }
                vc?.refreshData()
            }
        }
    }

    // MARK: - Private Methods

    private func messageDidUpdated(entity: MessageEntity) {
        queue.async { [weak self] in
            guard let self else { return }
            // find updated msg model
            let _data = data
            let findModel = _data.first { model in
                return model.messageID == entity.id
            }
            // Refresh find model and cell
            if let findModel {
                let findModelStatus = String(describing: findModel.sendStatus)
                ChatILog("MessageManager messageDidUpdated entityId:\(entity.id) find, status:\(findModelStatus)")
                findModel.updateWithEntity(entity: entity)
                findModel.notifyModelUpdated()
            } else {
                ChatILog("MessageManager messageDidUpdated entityId:\(entity.id) not found in data")
            }
        }
    }

    private func messageDidRecalled(entity: MessageEntity) {
        queue.async { [weak self] in
            guard let self else { return }

            let _data = data
            var newModels = orderedData

            // find index and update msg model
            let findIndex = _data.firstIndex { model in
                return model.messageID == entity.id
            }
            if let findIndex {
                // Must transform new model, because model type is different
                let model = entity.transformModel(chatId: chatId, chatType: chatType)
                newModels.update(model, at: findIndex)
                ChatILog("MessageManager messageDidRecalled entityId: \(entity.id) index: \(findIndex)")
            }

            // find and update all message quote model
            _data.forEach { model in
                if model.quoteModel?.messageID == entity.id {
                    model.updateQuoteModel(quoteEntity: entity)
                }
            }

            safeSetData(models: newModels)

            DispatchQueue.asyncMain { [weak self] in
                guard let self else { return }
                vc?.refreshData()
            }
        }
    }

    private func messageDidDeleted(messageID: String) {
        queue.async { [weak self] in
            guard let self else { return }
            var _data = orderedData
            // Index of the deleted message
            let messageIndex = _data.firstIndex { $0.messageID == messageID }
            guard let messageIndex else {
                return
            }
            let messageModel = _data[messageIndex]

            /// The message list is inverted: the message above is Index+1, the message below is Index-1
            let frontIndex = messageIndex + 1
            let frontModel = _data.elements.value(of: frontIndex)
            let nextIndex = messageIndex - 1
            let nextModel = _data.elements.value(of: nextIndex)
            // The message above is a date message
            if let frontModel, frontModel.messageType == .date {
                // The message below does not exist or is also a date message
                if nextModel == nil || nextModel?.messageType == .date {
                    // Delete the date message above
                    _data.remove(frontModel)
                    ChatILog("MessageManager messageDidDeleted delete front date model: \(frontModel.messageID)")
                }
            }

            _data.remove(messageModel)
            ChatILog("MessageManager messageDidDeleted delete model: \(messageModel.messageID)")

            // find and update all message quote model
            if let entity = MessageOpr.shared.find(id: messageID) {
                _data.forEach { model in
                    if model.quoteModel?.messageID == messageID {
                        model.updateQuoteModel(quoteEntity: entity)
                    }
                }
            }

            safeSetData(models: _data)

            DispatchQueue.asyncMain { [weak self] in
                guard let self else { return }
                vc?.refreshData()
            }
        }
    }
}
