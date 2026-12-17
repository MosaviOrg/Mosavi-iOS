//
//  ChatMsgSendService+Media.swift
//  MOSS
//

import MossClientDB
import MossClientNet
import MossClientRelay
import Foundation
import HXPhotoPicker
import Photos
import MossNostrKit
import MossKit

extension ChatMsgSendService {

    /// Sends a message with a file: compresses and uploads the file, and creates a new event
    /// The new event must be saved (not yet in the database) and the old event must be deleted from the table
    func sendWithMedia(
        event: MessageEvent,
        msgEntity: MessageEntity,
        chatType: ChatType
    ) async throws {
        let startTime = Date().currentTimeMillis
        var compressedTime: Int = startTime
        var uploadedTime: Int = startTime
        do {
            // Check whether the task was cancelled
            try Task.checkCancellation()
            // Compress the file
            let msgExtra = try await compress(msgEntity: msgEntity)
            if msgExtra != nil {
                msgEntity.extra = msgExtra
            }
            compressedTime = Date().currentTimeMillis

            // Check whether the task was cancelled
            try Task.checkCancellation()
            if let result = try await upload(msgEntity: msgEntity) {
                msgEntity.extra = result.extra
                msgEntity.plaintext = result.plaintext
            }

            uploadedTime = Date().currentTimeMillis
        } catch is CancellationError {
            throw CancellationError()
        } catch FileUploadError.cancelled {
            throw CancellationError()
        } catch {
            if Task.isCancelled {
                throw CancellationError()
            }
            ChatELog("sendWithMedia failed msg: \(msgEntity.description), error: \(error)")
            // Compression or upload failed
            throw ChatMsgSendSerivceError.compressOrUploadFailed
        }

        // Check whether the task was cancelled
        try Task.checkCancellation()
        if let newEvent = updateDB(event: event, msgEntity: msgEntity, chatType: chatType) {
            let endTime = Date().currentTimeMillis
            ChatILog("""
            sendWithMedia msg: \(msgEntity.description)
            startTime: \(startTime)ms, compressTime: \(compressedTime - startTime)ms, uploadTime: \(uploadedTime - compressedTime)ms, endTime: \(endTime)ms,
            newEventId: \(newEvent.id), kind: \(newEvent.kind.rawValue)
            """)
            // update media msg id map
            mediaMsgIDMapping[msgEntity.id] = newEvent.id
            // Send a message
            // If chatType is dm, newEvent is a DirectMessageEvent
            // If chatType is channel, newEvent is a ChannelMessageEvent
            // If chatType is group, newEvent is a RumorEvent
            await sendPlainTextEvent(event: newEvent, messageEntity: msgEntity, chatType: chatType)
        }
    }

    // MARK: - Private

    /// Compress the file
    private func compress(msgEntity: MessageEntity) async throws -> MessageExtra? {
        guard let extra = msgEntity.extra, var mediaExtra = extra.media else {
            return nil
        }
        // Return directly if already compressed
        if mediaExtra.isCompressed {
            return nil
        }
        ChatILog("ChatMsgSendService compress start msgId: \(msgEntity.id) mediaExtra: \(mediaExtra)")
        let result = try await ChatMsgSendHelper.compressMedia(localPath: mediaExtra.localPath, localIdentifier: mediaExtra.localIdentifier, mediaType: msgEntity.type)
        // save old path for removing old file if needed
        let oldPath = mediaExtra.localPath
        let newPath = result.path
        // Compressed: set the new file path
        mediaExtra.isCompressed = true
        mediaExtra.localPath = newPath
        let newExtra = extra.merge(MessageExtra(media: mediaExtra))

        // After compression, update the compressed width and height
        let tags = mergEventTagWith(dim: (width: result.width, height: result.height), msgEntity: msgEntity)
        // Update entity tags
        msgEntity.tags = tags

        ChatILog("ChatMsgSendService compress success msgId: \(msgEntity.id) newExtra: \(newExtra), tags: \(tags)")
        // Update the database
        try UserDatabaseHelper.run(transaction: { [weak self] _ in
            guard let self else {
                return
            }
            try messageOpr.updateExtra(id: msgEntity.id, extra: newExtra, needNotification: true)
            try messageOpr.updateTags(id: msgEntity.id, tags: tags)
        })
        removeOldMediaIfNeeded(oldPath: oldPath, newPath: newPath)
        return newExtra
    }

    /// Upload the file
    private func upload(msgEntity: MessageEntity) async throws -> FileResult? {
        guard let extra = msgEntity.extra, var mediaExtra = extra.media else {
            return nil
        }
        // If already uploaded
        // Check whether plaintext is an http url
        if mediaExtra.isUploaded, msgEntity.plaintext.hasPrefix("https://") {
            return nil
        }

        // Get the file path
        let fullPath = FileManager.getAbsolutePath(mediaExtra.localPath)
        let fileURL = URL(fileURLWithPath: fullPath)

        ChatILog("ChatMsgSendService upload start msgId: \(msgEntity.id), type: \(msgEntity.type.rawValue)")

        let uploadResult = try await FileUploadService.shared.upload(
            fileURL: fileURL,
            executionKind: uploadExecutionKind(for: msgEntity.type)
        )

        let plaintext = uploadResult.downloadPath

        let tags = mergeEventTagWith(uploadResult: uploadResult, msgEntity: msgEntity)
        msgEntity.tags = tags

        // Uploaded: update mediaExtra
        mediaExtra.isUploaded = true
        let newExtra = extra.merge(MessageExtra(media: mediaExtra))

        ChatILog("ChatMsgSendService upload success msgId: \(msgEntity.id), type: \(msgEntity.type.rawValue)")

        // Update the database
        try UserDatabaseHelper.run(transaction: { [weak self] _ in
            guard let self else {
                return
            }
            try messageOpr.updateExtra(id: msgEntity.id, extra: newExtra)
            try messageOpr.updatePlaintext(id: msgEntity.id, plaintext: plaintext)
            try messageOpr.updateTags(id: msgEntity.id, tags: tags)
        })
        return FileResult(extra: newExtra, plaintext: plaintext)
    }

    /// Update DB
    /// Deletes the old event from the database
    /// creates a new event and saves it with status pending
    /// and returns the new event
    private func updateDB(
        event: MessageEvent,
        msgEntity: MessageEntity,
        chatType: ChatType
    ) -> MessageEvent? {
        var newEvent = event
        var eventWithDecryptedTagExtra: MessageEventOfDM?
        do {
            // Create a new temporary event
            switch chatType {
            case .dm:
                let dm = try dmSender.generateEvent(
                    recipient: msgEntity.chatId,
                    plaintext: msgEntity.plaintext,
                    messageType: msgEntity.type,
                    quote: nil,
                    tagExtra: msgEntity.tagExtra
                )
                newEvent = dm
                // The DM event saved to the database needs the filename in tagExtra decrypted first
                eventWithDecryptedTagExtra = dm.copy()
                eventWithDecryptedTagExtra?.decryptedTagExtra(using: keypair)

            case .channel:
                newEvent = try channelSender.generateEvent(
                    channelId: msgEntity.chatId,
                    content: msgEntity.plaintext,
                    messageType: msgEntity.type,
                    quote: nil,
                    tagExtra: msgEntity.tagExtra
                )
            case .group:
                // For group messages a rumor is created
                let genkey = try GroupHelper.getNewestGenkey(msgEntity.chatId)
                newEvent = try groupSender.generateRumor(
                    groupId: msgEntity.chatId,
                    genPubkey: genkey.publicKeyHex,
                    plaintext: msgEntity.plaintext,
                    messageType: msgEntity.type,
                    quote: nil,
                    tagExtra: msgEntity.tagExtra
                )
            case .team:
                break
            }
            // Re-fetch the newEvent ttl value
            // The ttl may have changed while compressing/uploading video or images, leaving the new event's ttl inconsistent with the old messageEntity
            if let ttlString = newEvent.firstValueForTagName(.ttl), let ttl = Int(ttlString) {
                msgEntity.extra?.barTTL = ttl
            } else {
                msgEntity.extra?.barTTL = nil
            }

            try UserDatabaseHelper.run(transaction: { [weak self] _ in
                guard let self else {
                    return
                }
                // Save the new temporary event with status pending
                try messageOpr.upsert(
                    event: eventWithDecryptedTagExtra ?? newEvent,
                    plaintext: msgEntity.plaintext,
                    messageState: .pending,
                    extra: msgEntity.extra
                )
                // Delete the old event
                messageOpr.delete(id: msgEntity.id, tempMsg: true)
            })
            return newEvent
        } catch {
            ChatELog("updateDB failed msg: \(msgEntity.description), error: \(error)")
            // Saving failed: update the database status to failed
            try? messageOpr.updateState(id: msgEntity.id, chatId: msgEntity.chatId, state: .failed)
            return nil
        }
    }

    private func removeOldMediaIfNeeded(oldPath: String, newPath: String) {
        // Whether to delete the original file
        guard oldPath != newPath else {
            return
        }
        let fullPath = FileManager.getAbsolutePath(oldPath)
        try? FileManager.default.removeItem(atPath: fullPath)
    }

    /// Updates the extra in the event tags and returns the new tags
    private func mergEventTagWith(dim: (width: Int, height: Int), msgEntity: MessageEntity) -> [MossNostrKit.Tag] {
        var tagExtra = msgEntity.tagExtra
        tagExtra?.dim = (width: dim.width, height: dim.height)

        var tags = msgEntity.tags.filter { $0.name != TagName.extra.rawValue }
        if let str = tagExtra?.toJsonString() {
            tags.append(Tag.extra(str))
        }
        return tags
    }

    /// Updates the fileKey / thumbnail in the event tags and returns the new tags
    private func mergeEventTagWith(
        uploadResult: FileUploadResult,
        msgEntity: MessageEntity
    ) -> [MossNostrKit.Tag] {
        var tagExtra = msgEntity.tagExtra
        tagExtra?.fileKey = uploadResult.fileKey?.base64EncodedString()
        if let thumbnailDownloadPath = uploadResult.thumbnailDownloadPath {
            tagExtra?.thumbnail = thumbnailDownloadPath
        }

        var tags = msgEntity.tags.filter { $0.name != TagName.extra.rawValue }
        if let str = tagExtra?.toJsonString() {
            tags.append(Tag.extra(str))
        }
        return tags
    }

    /// Maps the chat message type to the upload execution type.
    /// Only real image / video messages trigger auxiliary resource uploads; file messages always use `.singleAsset`.
    private func uploadExecutionKind(
        for messageType: MessageType
    ) -> FileUploadExecutionKind {
        switch messageType {
        case .image:
            return .imageBundle
        case .video:
            return .videoBundle
        default:
            return .singleAsset
        }
    }

    struct FileResult {
        let extra: MessageExtra
        let plaintext: String
    }
}
