//
//  GroupService+Event.swift
//  MOSS
//

import MossClientDB
import MossClientRelay
import MossNostrKit

extension GroupService {
    /// Group creation -> notification message kind=1059 #k=3042 msg_type=10
    internal func createGroupCreatedMsgEvent(
        groupId id: String,
        genkey: KeyPair,
        groupName name: String,
        createdAt: Int64
    ) throws -> GiftWrapEvent {
        let createNotification = NotificationMessage.create(
            info: NotificationMessage.CreateInfo(
                founder: self.userName,
                groupName: name
            )
        )
        let sendGroupMessage = SendGroupMessage(keyPair: keypair)
        let event = try sendGroupMessage.generateNotificationEvent(
            groupID: id,
            genPubkey: genkey.publicKeyHex,
            notification: createNotification,
            createdAt: createdAt
        )
        return event
    }

    /// Owner/admin adds members
    /// A regular member invites other users
    /// -> notification message kind=1059 #k=3042 msg_type=10
    internal func createMemberAddedMsgEvent(
        groupId id: String,
        genkey: KeyPair,
        addedMembers: [String],
        createdAt: Int64 = Int64(AppDelegate.currentTimestamp)
    ) throws -> GiftWrapEvent {
        // Get the username of the last user in the list of members about to join
        guard let lastAddPubkey = addedMembers.last else {
            throw GroupServiceError.memberNotFound
        }
        let lastAddMetadata = userMetadataOpr.find(pubkey: lastAddPubkey)
        let username = lastAddMetadata?.userName ?? NostrUtils.shortenPubkey(lastAddPubkey)
        let addNotification = NotificationMessage.add(
            info: NotificationMessage.AddInfo(
                founder: self.userName,
                username: username,
                number: addedMembers.count - 1,
                pubkeys: addedMembers
            )
        )
        let sendGroupMessage = SendGroupMessage(keyPair: keypair)
        let event = try sendGroupMessage.generateNotificationEvent(
            groupID: id,
            genPubkey: genkey.publicKeyHex,
            notification: addNotification,
            createdAt: createdAt
        )
        return event
    }

    /// Owner/admin removes members -> notification message kind=1059 #k=3042 msg_type=10
    internal func createMemberRemovedMsgEvent(
        groupId id: String,
        genkey: KeyPair,
        removedMembers: [String]
    ) throws -> GiftWrapEvent {
        // Get the username of the last user in the list of members about to be removed
        guard let lastRemovePubkey = removedMembers.last else {
            throw GroupServiceError.memberNotFound
        }
        let lastRemoveMetadata = userMetadataOpr.find(pubkey: lastRemovePubkey)
        let username = lastRemoveMetadata?.userName ?? NostrUtils.shortenPubkey(lastRemovePubkey)
        let notification = NotificationMessage.remove(
            info: NotificationMessage.RemoveInfo(
                founder: self.userName,
                username: username,
                number: removedMembers.count - 1,
                pubkeys: removedMembers
            )
        )

        let sendGroupMessage = SendGroupMessage(keyPair: keypair)
        let event = try sendGroupMessage.generateNotificationEvent(
            groupID: id,
            genPubkey: genkey.publicKeyHex,
            notification: notification
        )
        return event
    }

    /// Group renamed -> notification message kind=1059 #k=3042 msg_type=10
    internal func createRenameMsgEvent(
        groupId id: String,
        genkey: KeyPair,
        name: String
    ) throws -> GiftWrapEvent {
        let notification = NotificationMessage.rename(
            info: NotificationMessage.RenameInfo(
                founder: self.userName,
                groupName: name
            )
        )
        let sendGroupMessage = SendGroupMessage(keyPair: keypair)
        let event = try sendGroupMessage.generateNotificationEvent(
            groupID: id,
            genPubkey: genkey.publicKeyHex,
            notification: notification
        )
        return event
    }

    /// Owner/admin adds admins -> notification message kind=1059 #k=3042 msg_type=10
    internal func createAddedAdminMsgEvent(
        groupId id: String,
        genkey: KeyPair,
        adminPubkeys: [String]
    ) throws -> GiftWrapEvent {
        let adminNames = adminPubkeys.compactMap { pubkey in
            return userMetadataOpr.findAliasUserName(pubkey: pubkey, includeAlias: false)
        }
        let adminInfo = NotificationMessage.AddAdminInfo(
            ownerName: self.userName,
            adminNames: adminNames,
            adminPubkeys: adminPubkeys
        )
        let notification = NotificationMessage.addAdmin(info: adminInfo)
        let sendGroupMessage = SendGroupMessage(keyPair: keypair)
        let event = try sendGroupMessage.generateNotificationEvent(
            groupID: id,
            genPubkey: genkey.publicKeyHex,
            notification: notification
        )
        return event
    }

    /// Owner/admin removes admins -> notification message kind=1059 #k=3042 msg_type=10
    internal func createRemovedAdminMsgEvent(
        groupId id: String,
        genkey: KeyPair,
        adminPubkeys: [String]
    ) throws -> GiftWrapEvent {
        let adminNames = adminPubkeys.compactMap { pubkey in
            return userMetadataOpr.findAliasUserName(pubkey: pubkey, includeAlias: false)
        }
        let adminInfo = NotificationMessage.RemoveAdminInfo(
            ownerName: self.userName,
            adminNames: adminNames,
            adminPubkeys: adminPubkeys
        )
        let notification = NotificationMessage.removeAdmin(info: adminInfo)
        let sendGroupMessage = SendGroupMessage(keyPair: keypair)
        let genkey = try GroupHelper.getNewestGenkey(id)
        let event = try sendGroupMessage.generateNotificationEvent(
            groupID: id,
            genPubkey: genkey.publicKeyHex,
            notification: notification
        )
        return event
    }

    /// User joins the group by scanning a QR code
    /// User joins the group via a group card
    /// -> notification message kind=1059 #k=3042 msg_type=10
    /// - Parameters:
    ///   - pubkey: my own public key
    internal func createJoinMsgEvent(
        groupId: String,
        genkey: KeyPair,
        pubkey: String
    ) throws -> GiftWrapEvent {
        let userName = userMetadataOpr.findAliasUserName(pubkey: pubkey, includeAlias: false)
        /* Create the notification event for myself joining the group */
        let notification = NotificationMessage.join(
            info: NotificationMessage.JoinInfo(
                username: userName,
                pubkey: pubkey
            )
        )
        let sendGroupMessage = SendGroupMessage(keyPair: keypair)
        let event = try sendGroupMessage.generateNotificationEvent(
            groupID: groupId,
            genPubkey: genkey.publicKeyHex,
            notification: notification
        )
        return event
    }

    /// Send the notification event when the group is dissolved
    func buildDisbandedEvent(
        keyPair: KeyPair,
        id: String,
        genkey: KeyPair,
        founder: String
    ) throws -> GiftWrapEvent {
        let notification = NotificationMessage.disbanded(
            info: NotificationMessage.DisbandedInfo(
                founder: founder
            )
        )
        let sendGroupMessage = SendGroupMessage(keyPair: keyPair)
        let noticeEvent = try sendGroupMessage.generateNotificationEvent(
            groupID: id,
            genPubkey: genkey.publicKeyHex,
            notification: notification
        )
        return noticeEvent
    }

    /// Send the notification event when the transferee accepts after the owner transfers the group
    func buildChangeOwnerEvent(
        keyPair: KeyPair,
        id: String,
        genkey: KeyPair,
        newOwnerPubkey: String,
        newOwnerName: String
    ) throws -> GiftWrapEvent {
        let info = NotificationMessage.ChangeOwnerInfo(
            newOwnerPubkey: newOwnerPubkey,
            newOwnerName: newOwnerName
        )
        let notification = NotificationMessage.changeOwner(info: info)
        let sendGroupMessage = SendGroupMessage(keyPair: keyPair)
        let event = try sendGroupMessage.generateNotificationEvent(
            groupID: id,
            genPubkey: genkey.publicKeyHex,
            notification: notification
        )
        return event
    }

    /// When a member leaves on their own, the client generates a leave message locally, visible only to themselves
    func appendLeaveMsg(groupId: String) throws {
        let myPubkey = keypair.publicKeyHex
        // Generate the leave-group message
        let msgContent = NotificationMessage.leave(
            info: NotificationMessage.LeaveInfo(
                username: "",
                pubkeys: [myPubkey]
            )
        )
        guard let plaintext = msgContent.toJsonString() else {
            throw GroupServiceError.invalidInput
        }
        let genkey = try GroupHelper.getNewestGenkey(groupId)

        try MessageOpr.shared.insert(
            chatId: groupId,
            plaintext: plaintext,
            author: myPubkey,
            recipient: genkey.publicKeyHex,
            // Use the time of leaving plus 1s
            createdAt: Int64(Date().currentTimestamp),
            kind: .groupMessage,
            type: .notification,
            isUpdateChat: true
        )
    }
}
