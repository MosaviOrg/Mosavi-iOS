//
//  EncryptedFileMessageModel.swift
//  MOSS
//

import MossClientDB
import MossClientCore
import Foundation
import MossClientNet
import MossKit
import MossNostrKit

final class EncryptedFileMessageModel: MessageFileModel, EncryptedMessageModelProtocol {
    private(set) var encryptedSource: EncryptedMessageSource?

    override func updateWithEntity(entity: MessageEntity) {
        super.updateWithEntity(entity: entity)
        encryptedSource = EncryptedMessageSourceBuilder.buildSource(from: entity)
    }

    override var fileCacheURL: URL? {
        guard let encryptedSource else {
            return nil
        }
        let localURL = EncryptedRemoteDownloadService.shared.cachedFileURL(source: encryptedSource)
        return FileManager.default.fileExists(atPath: localURL.path) ? localURL : nil
    }

    override var fileCacheExists: Bool {
        fileCacheURL != nil
    }

    override func downloadFile() {
        guard !isDownloading else {
            return
        }
        guard let encryptedSource else {
            return
        }
        // File messages keep the "download and decrypt completely after tap" interaction and do not use the streaming playback path.
        isDownloading = true
        fileDelegate?.fileDownloadStart()

        Task { [weak self] in
            guard let self else {
                return
            }
            do {
                _ = try await EncryptedRemoteDownloadService.shared.downloadFile(source: encryptedSource)
                isDownloading = false
                finishDownload(error: nil)
                NotificationCenter.default.post(name: .MessageFileDownloadSuccess, object: self)
            } catch {
                MSLogger.error("Encrypted file download failed: \(error)")
                isDownloading = false
                finishDownload(error: error)
            }
        }
    }
}
