//
//  Test.swift
//  MOSSTests
//

import Foundation
import MossNostrKit

/// Randomly generated keypairs used only by unit tests.
extension KeyPair {
    static var test: KeyPair {
        KeyPair(nsec: "nsec1pkypw4p9rnk8njdl6dcjds0mtdar44kxdufj3n8wkjg9m6m82qmsvrvlxq")!
    }

    static var test2Pubkey: String = "920a4e0ec62e55fbccc195d5adc6735e4e55acd7c11c7c1d1c0197a7c765c4e6"
    static var test2: KeyPair {
        let privKey = "9b7156679e2dafaf77d252ff35bbf0875e72284bc468f14920c2fc7a62993e46"
        return KeyPair(privateKeyHex: privKey)!
    }
}
