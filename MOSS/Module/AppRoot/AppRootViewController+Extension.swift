//
//  AppRootViewController+Extension.swift
//  MOSS
//

import MossClientDB
import Foundation
import MossNostrKit

extension AppRootViewController {

    /// Tears down the old account's Extension runtime environment.
    /// Must be called before cleaning up the old account's main database, so sync tasks do not keep accessing a released database.
    func clearExtension(old: KeyPair?) {
        guard let old else { return }
        stopObservingMetadataDidUpsert()
        clearExtensionCache()
        extensionService.clearDB(pubkey: old.publicKeyHex)
        extensionService.userPubkey = nil
        extensionService.userPrivateKey = nil
    }

    /// Initializes the new account's Extension database and shared cache.
    /// Must be called after the new account's main database is initialized.
    func configExtension(new: KeyPair?) {
        guard let new else {
            extensionService.userPubkey = nil
            extensionService.userPrivateKey = nil
            return
        }
        extensionService.userPubkey = new.publicKeyHex
        extensionService.userPrivateKey = new.privateKeyHex
        if extensionService.createDB(pubkey: new.publicKeyHex, recreateUnreadable: true) != nil {
            refillExtensionDatabaseIfNeeded(keyPair: new)
        }
        buildExtensionCache()
        buildSharedExtensionConfig()
        observeMetadataDidUpsert()
    }

    private func buildExtensionCache() {
        metadataSyncQueue.addOperation {
            var chatData: ExtensionService.ChatData = [:]
            // Setup contact extension info
            let contactList = ContactOpr.shared.list()
            contactList.forEach { contact in
                let pubkey = contact.pubkey
                var chatStruct: ChatDataStruct = [:]
                if let userMetadata = UserMetadataOpr.shared.find(pubkey: pubkey) {
                    let alias = userMetadata.alias
                    chatStruct[.alias] = alias
                    let name = userMetadata.displayName ?? userMetadata.name
                    chatStruct[.name] = name
                }
                if let contact = ChatOpr.shared.find(id: pubkey) {
                    chatStruct[.isMute] = contact.isMute
                }
                chatData[contact.pubkey] = chatStruct
            }

            // setup group extension info
            let groupList = GroupMetadataOpr.shared.list()
            groupList.forEach { group in
                let groupId = group.id
                var chatStruct: ChatDataStruct = [:]
                chatStruct[.alias] = group.remark
                chatStruct[.name] = group.name
                if let contact = ChatOpr.shared.find(id: groupId) {
                    chatStruct[.isMute] = contact.isMute
                }
                chatData[groupId] = chatStruct
            }

            // setup channel extension info
            let channelList = ChannelMetadataOpr.shared.listJoiningChannels()
            channelList.forEach { channel in
                let channelId = channel.id
                var chatStruct: ChatDataStruct = [:]
                chatStruct[.alias] = channel.remark
                chatStruct[.name] = channel.name
                if let chatEntity = ChatOpr.shared.find(id: channelId) {
                    chatStruct[.isMute] = chatEntity.isMute
                }
                chatData[channelId] = chatStruct
            }
            extensionService.setupExtensionChatData(chatData: chatData)
        }
    }

    /// Copies group keys and user names into the extension database when it is empty, for
    /// example after it was created or after a plaintext database from an earlier version was
    /// replaced. Both come from the main database, so nothing is lost when the cache is rebuilt.
    private func refillExtensionDatabaseIfNeeded(keyPair: KeyPair) {
        metadataSyncQueue.addOperation {
            if ExtensionGroupkeyOpr.shared.findLast() == nil {
                ExtensionGroupKeyTask(keyPair: keyPair).syncGroupKey()
            }
            if ExtensionUserEntityOpr.shared.isEmpty {
                VersionService.copyUserNamesIntoExtensionDB()
            }
        }
    }

    private func clearExtensionCache() {
        extensionService.clearExtensionChatData()
        extensionService.clearExtensionSharedConfig()
    }

    /// Saves file limits for the extension, used by the share extension
    private func buildSharedExtensionConfig() {
        let config = SharedExtensionConfig(
            maxMbOfMsgImage: AppSettings.Chat.maxMbOfMsgImage,
            maxMbOfMsgVideo: AppSettings.Chat.maxMbOfMsgVideo,
            maxMbOfMsgFile: AppSettings.Chat.maxMbOfMsgFile,
            maxNumberOfSharedFiles: AppSettings.Chat.maxNumberOfSharedFiles
        )
        extensionService.sharedConfig = config
    }
}

// MARK: - Main Database Observer

extension AppRootViewController {
    /// Observes Metadata changes in the main database and syncs them to the Extension's shared data.
    func observeMetadataDidUpsert() {
        guard metadataDidUpsertObservers.isEmpty else {
            return
        }
        metadataDidUpsertObservers = [
            observeUserMetadataDidUpsert(),
            observeGroupMetadataDidUpsert(),
            observeChannelMetadataDidUpsert()
        ]
    }

    /// Stops syncing Metadata for the current account and waits for running tasks to finish.
    func stopObservingMetadataDidUpsert() {
        metadataDidUpsertObservers.forEach {
            NotificationCenter.default.removeObserver($0)
        }
        metadataDidUpsertObservers.removeAll()
        metadataSyncQueue.cancelAllOperations()
        metadataSyncQueue.waitUntilAllOperationsAreFinished()
    }

    private func observeUserMetadataDidUpsert() -> NSObjectProtocol {
        NotificationCenter.default.addObserver(
            forName: .UserMetadataEntityDidUpserted,
            object: nil,
            queue: nil
        ) { [weak self] notification in
            guard let self,
                  let pubkey = notification.object as? String else {
                return
            }
            metadataSyncQueue.addOperation { [weak self] in
                guard self != nil,
                      let entity = UserMetadataOpr.shared.find(pubkey: pubkey) else {
                    return
                }
                extensionService.upsert(
                    pubkey: entity.pubkey,
                    name: entity.userName,
                    alias: entity.userAlias
                )

                guard entity.userAlias != nil
                        || ContactOpr.shared.find(pubkey: pubkey) != nil
                        || extensionService.getChatStruct(key: pubkey) != nil else {
                    return
                }
                extensionService.updateExtensionChat(
                    key: pubkey,
                    name: entity.userName,
                    alias: entity.userAlias ?? ""
                )
            }
        }
    }

    private func observeGroupMetadataDidUpsert() -> NSObjectProtocol {
        NotificationCenter.default.addObserver(
            forName: .GroupMetadataEntityDidUpserted,
            object: nil,
            queue: nil
        ) { [weak self] notification in
            guard let self,
                  let groupId = notification.object as? String else {
                return
            }
            metadataSyncQueue.addOperation { [weak self] in
                guard self != nil,
                      let entity = GroupMetadataOpr.shared.find(id: groupId) else {
                    return
                }
                extensionService.updateExtensionChat(
                    key: groupId,
                    name: entity.name,
                    alias: entity.remark ?? ""
                )
            }
        }
    }

    private func observeChannelMetadataDidUpsert() -> NSObjectProtocol {
        NotificationCenter.default.addObserver(
            forName: .ChannelMetadataEntityDidUpserted,
            object: nil,
            queue: nil
        ) { [weak self] notification in
            guard let self,
                  let channelId = notification.object as? String else {
                return
            }
            metadataSyncQueue.addOperation { [weak self] in
                guard self != nil,
                      let entity = ChannelMetadataOpr.shared.find(id: channelId) else {
                    return
                }
                extensionService.updateExtensionChat(
                    key: channelId,
                    name: entity.name,
                    alias: entity.remark ?? ""
                )
            }
        }
    }
}
