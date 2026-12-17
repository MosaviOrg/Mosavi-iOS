//
//  ChatMsgSendService+Relationship.swift
//  MOSS
//

import MossClientDB

extension ChatMsgSendService {
    typealias ChatIdOrPubkey = String

    enum RelationshipError: Error {
        case blocked
        case deleted
    }

    private static var relationshipLockKey: UInt8 = 0
    private var relationshipLock: NSLock {
        get {
            let value = objc_getAssociatedObject(self, &ChatMsgSendService.relationshipLockKey) as? NSLock
            return value ?? NSLock()
        }
        set {
            objc_setAssociatedObject(self, &ChatMsgSendService.relationshipLockKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }

    static var relationshipKey: UInt8 = 0
    /// User relationship
    private var relationship: [ChatIdOrPubkey: UserRelationshipValue] {
        get {
            let value = objc_getAssociatedObject(self, &ChatMsgSendService.relationshipKey) as? [ChatIdOrPubkey: UserRelationshipValue]
            return value ?? [:]
        }
        set {
            objc_setAssociatedObject(self, &ChatMsgSendService.relationshipKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }

    /// update relationship from DB
    func updateRelationship(_ pubkey: ChatIdOrPubkey) {
        relationshipLock.lock()
        defer { relationshipLock.unlock() }
        let data = ContactRelationshipOpr.shared.getRelationship(with: pubkey)
        relationship[pubkey] = data
        if data.contains(.blockedFromOther) {
            // Blocked by the peer: cancel all tasks for the pubkey
            cancelTask(chatId: pubkey)
        } else if data.contains(.deletedFromOther) {
            // Deleted by the peer: cancel all tasks for the pubkey
            cancelTask(chatId: pubkey)
        }
    }

    /// Gets the user relationship
    func getRelationship(_ pubkey: ChatIdOrPubkey) -> UserRelationshipValue {
        relationshipLock.lock()
        defer { relationshipLock.unlock() }
        if let value = relationship[pubkey] {
            return value
        }
        let data = ContactRelationshipOpr.shared.getRelationship(with: pubkey)
        relationship[pubkey] = data
        return data
    }

    /// Checks the user relationship
    func checkRelationship(_ pubkey: ChatIdOrPubkey) throws {
        let relationship = getRelationship(pubkey)
        if relationship.contains(.blockedFromOther) {
            // Blocked by the peer
            throw RelationshipError.blocked
        } else if relationship.contains(.deletedFromOther) {
            // Deleted by the peer
            throw RelationshipError.deleted
        }
    }

}
