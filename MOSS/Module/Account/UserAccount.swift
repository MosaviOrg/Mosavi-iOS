//
//  UserAccount.swift
//  MOSS
//

import MossNostrKit

/// Account info used at runtime; not persisted.
struct UserAccount {
    let keyPair: KeyPair?
    private(set) var metadata: UserMetadata?

    /// Replaces the runtime account's Metadata
    mutating func updataMetadata(metadata: UserMetadata) {
        self.metadata = metadata
    }
}

extension UserAccount: CustomStringConvertible {
    var description: String {
        return "UserAccount(metadata: \(String(describing: metadata)))"
    }
}
