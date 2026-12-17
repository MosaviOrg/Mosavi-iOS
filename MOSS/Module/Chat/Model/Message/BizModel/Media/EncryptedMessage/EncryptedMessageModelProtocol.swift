//
//  EncryptedMessageModelProtocol.swift
//  MOSS
//

import Foundation
import MossClientNet

/// Provides a unified download source access point for encrypted message models.
protocol EncryptedMessageModelProtocol: AnyObject {
    var encryptedSource: EncryptedMessageSource? { get }
}
