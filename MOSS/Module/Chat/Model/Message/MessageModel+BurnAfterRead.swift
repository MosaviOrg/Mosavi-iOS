//
//  MessageModel+BurnAfterRead.swift
//  MOSS
//

import MossClientDB
import Foundation

extension MessageModel {

    private static var ttlKey: UInt8 = 0

    /// Burn after reading: message display duration in seconds; nil means not a burn-after-reading message
    var ttl: Int? {
        get {
            return objc_getAssociatedObject(self, &Self.ttlKey) as? Int
        }
        set {
            objc_setAssociatedObject(self, &Self.ttlKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }

    private static var burnAtKey: UInt8 = 0

    /// Burn after reading: burn timestamp in seconds; nil means not a burn-after-reading message or not yet read
    var burnAt: Int64? {
        get {
            return objc_getAssociatedObject(self, &Self.burnAtKey) as? Int64
        }
        set {
            objc_setAssociatedObject(self, &Self.burnAtKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }

    internal func updateBARInfo(entity: MessageEntity) {
        self.ttl = entity.extra?.barTTL
        self.burnAt = entity.burnAt
    }

    var isBARMessage: Bool {
        if let ttl = ttl, ttl > 0 {
            return true
        }
        return false
    }

    var isBARFirstRead: Bool? {
        guard isBARMessage else {
            // Not a burn after read message
            return nil
        }
        if let burnAt = burnAt, burnAt > 0 {
            // Already read
            return false
        }
        // Not yet read
        return true
    }

    func caculateBurnAt() -> Int64? {
        guard let ttl = ttl, ttl > 0 else {
            // Not a burn after read message
            return nil
        }
        if let burnAt = burnAt, burnAt > 0 {
            // Already read
            return burnAt
        }
        if ownerType == .`self` {
            // For messages sent by self, compute the burn timestamp directly from event.createdAt
            let createdAt = date.timeIntervalSince1970
            return Int64(createdAt) + Int64(ttl)
        }
        // Not yet read; compute the burn timestamp from the current time
        let now = AppDelegate.currentTimestamp
        return Int64(now) + Int64(ttl)
    }

    /// Reads the message and sends burnAt to the server
    func readMessage() {
        // If this is the first read, send the read message
        guard isBARFirstRead == true, let _burnAt = caculateBurnAt() else {
            return
        }
        switch chatType {
        case .dm:
            BARService?.readMessage(id: messageID, burnAt: _burnAt)
        case .group:
            BARService?.readGroupMessage(id: messageID, burnAt: _burnAt)
        case .team, .channel:
            break
        }
    }

    /// Whether the BAR countdown should start; defaults to true, business subclasses may override with their own logic
    /// - Note: Some messages, such as files, can only start the burn-after-reading countdown after download (once the local file exists)
    @objc var shouldStartBurn: Bool {
        return true
    }
}
