//
//  ChatCallMetadataProtocol.swift
//  MOSS
//

import Foundation
import MossClientDB

/// Provides the name and avatar display data needed by the call UI.
protocol ChatCallMetadataProtocol {
    /// Display name of the call interface.
    var callName: String { get }
    /// Display avatar URL of the call interface.
    var callAvatartURL: URL? { get }
}

extension UserMetadataEntity: ChatCallMetadataProtocol {
    /// Uses the user alias as the call display name.
    var callName: String {
        aliasUserName
    }

    /// Uses the user profile avatar as the call avatar.
    var callAvatartURL: URL? {
        pictureURL
    }
}
