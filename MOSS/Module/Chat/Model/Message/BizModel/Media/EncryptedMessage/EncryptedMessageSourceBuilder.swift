//
//  EncryptedMessageSourceBuilder.swift
//  MOSS
//

import MossClientDB
import Foundation
import MossClientNet
import MossNostrKit

/// Extracts the unified input needed for encrypted download from a message entity.
enum EncryptedMessageSourceBuilder {
    /// Extracts fileKey from the message extra and combines it with plaintext into a unified download source.
    static func buildSource(from entity: MessageEntity) -> EncryptedMessageSource? {
        guard let tagExtra = entity.tagExtra,
              let fileKeyBase64 = tagExtra.fileKey,
              let fileKey = Data(base64Encoded: fileKeyBase64) else {
            return nil
        }
        return EncryptedMessageSource(
            plaintext: entity.plaintext,
            thumbPath: tagExtra.thumbnail,
            fileKey: fileKey,
            kind: sourceKind(for: entity.type)
        )
    }

    private static func sourceKind(for messageType: MessageType) -> EncryptedMessageSourceKind {
        switch messageType {
        case .image:
            return .image
        case .video:
            return .video
        case .voice:
            return .voice
        default:
            return .file
        }
    }
}
