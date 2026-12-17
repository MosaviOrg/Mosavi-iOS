//
//  EncryptedVoiceMessageModel.swift
//  MOSS
//

import MossClientDB
import MossClientCore
import Foundation
import MossClientNet
import MossNostrKit

final class EncryptedVoiceMessageModel: MessageVoiceModel, EncryptedMessageModelProtocol {
    private(set) var encryptedSource: EncryptedMessageSource?

    override func updateWithEntity(entity: MessageEntity) {
        encryptedSource = EncryptedMessageSourceBuilder.buildSource(from: entity)
        super.updateWithEntity(entity: entity)
    }

    override var voiceCacheURL: URL? {
        guard let encryptedSource else {
            return nil
        }
        let localURL = EncryptedRemoteDownloadService.shared.cachedFileURL(source: encryptedSource)
        return FileManager.default.fileExists(atPath: localURL.path) ? localURL : nil
    }

    override var voiceCacheExists: Bool {
        voiceCacheURL != nil
    }

    override func predownloadVoice(completion: ((Bool, URL?) -> Void)? = nil) {
        guard let encryptedSource else {
            completion?(false, nil)
            return
        }
        // Encrypted voice pre-downloads the full ciphertext and decrypts it into the local cache; playback prefers the plaintext cache.
        Task {
            do {
                let cacheURL = try await EncryptedRemoteDownloadService.shared.downloadFile(source: encryptedSource)
                completion?(true, cacheURL)
            } catch {
                MSLogger.error("Encrypted voice predownload failed: \(error)")
                completion?(false, nil)
            }
        }
    }

}
