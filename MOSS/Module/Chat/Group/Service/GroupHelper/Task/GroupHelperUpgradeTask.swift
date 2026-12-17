//
//  GroupHelperUpgradeTask.swift
//  MOSS
//

import MossClientDB
import MossClientRelay
import MossNostrKit

/// Upgrade legacy groups to new groups
final class GroupHelperUpgradeTask: GroupHelperTask, NIP44v2Encrypting, SignatureVerifying {
    typealias GroupId = String
    typealias UserPubkey = String

    /// Whether all legacy groups have been upgraded to new groups in the current process/session; if true, no further upgrade attempts are made for this user's legacy groups while the process is alive (reset after an app restart)
    static var isAllGroupUpgraded = [UserPubkey: Bool]()

    private var groupKeyEntities: [GroupId: GroupKeyEntity] = [:]
    private var metadataKeyEntities: [GroupId: GroupKeyEntity] = [:]

    private var metadataEvents: [GroupMetadataEvent] = []

    private var groupInfoList: [GroupId: GroupChatUpgradeRequestParams.GroupInfo] = [:]

    override func execute() async throws {
        if Self.isAllGroupUpgraded[userKeyPair.publicKeyHex] == true {
            return
        }
        let data = try await apiService.groupLatestGenkeyList()
        if data.genkeyList.isEmpty {
            Self.isAllGroupUpgraded[userKeyPair.publicKeyHex] = true
            return
        }
        await getGenkeyList(genkeyList: data.genkeyList)
        parseMetadataEvents()
        try await uploadGroupInfo()
    }

    /// Get the genkeys of the groups that need upgrading
    private func getGenkeyList(genkeyList: [GroupChatLatestGenkeyListResponse.Item]) async {
        genkeyList.forEach { item in
            do {
                let genkey = try GroupHelper.decryptGenkey(userKeyPair: userKeyPair, encryptedKey: item.encryptedKey, encryptPubkey: item.encryptPubkey)
                let entity = GroupKeyEntity(
                    id: item.groupId,
                    pubkey: genkey.publicKeyHex,
                    privkey: genkey.privateKeyHex,
                    ver: item.genkeyVer
                )
                groupKeyEntities[item.groupId] = entity
            } catch {
                ChatELog("<<GroupHelperUpgradeTask>> \(requestId) Decrypt group: \(item.groupId) genkey failed: \(error.localizedDescription)")
            }

            do {
                let metadataKey = try GroupHelper.decryptGenkey(userKeyPair: userKeyPair, encryptedKey: item.metadataEncryptedKey, encryptPubkey: item.metadataEncryptPubkey)
                let metadataEntity = GroupKeyEntity(
                    id: item.groupId,
                    pubkey: metadataKey.publicKeyHex,
                    privkey: metadataKey.privateKeyHex,
                    ver: 0  // The metadata genkey version is not needed for now
                )
                metadataKeyEntities[item.groupId] = metadataEntity

                // The metadata gift wrap comes over HTTP, not from a relay: verify it first.
                if FetchedEventFilter.isValid(item.metadataEvent, source: "groupLatestGenkeyList"),
                   let rumor = self.unwrapEvent(item.metadataEvent, with: metadataEntity) {
                    let metadataEvent = GroupMetadataEvent.from(rumor)
                    self.metadataEvents.append(metadataEvent)
                }
            } catch {
                ChatELog("<<GroupHelperUpgradeTask>> \(requestId) Decrypt group: \(item.groupId) metadata genkey failed: \(error.localizedDescription)")
            }
        }

        ChatILog("<<GroupHelperUpgradeTask>> \(requestId) Fetched \(genkeyList.count) group for upgrade, decrypted \(groupKeyEntities.count) genkeys, decrypted \(metadataKeyEntities.count) metadata genkeys, parsed \(metadataEvents.count) metadata events")
    }

    /// Decrypt a giftwrap event
    /// - Parameter event: the NostrEvent
    /// - Returns: the decrypted rumor event, or nil if decryption fails
    private func unwrapEvent(_ event: NostrEvent, with genkeyEntity: GroupKeyEntity) -> NostrEvent? {
        do {
            guard let event = event as? GiftWrapEvent else {
                ChatELog("<<GroupHelperUpgradeTask>> \(requestId) Event is not GiftWrapEvent")
                return nil
            }
            // Look up the matching genkey in groupKeyEntities
            guard let keyPair = KeyPair(privateKeyHex: genkeyEntity.privkey) else {
                ChatELog("<<GroupHelperUpgradeTask>> Missing genkey for genPubkey: \(genkeyEntity.pubkey)")
                return nil
            }
            let rumor = try event.unsealedRumor(using: keyPair)
            return rumor
        } catch {
            ChatELog("<<GroupHelperUpgradeTask>> \(requestId) Unwrap event: \(event.id) failed: \(error.localizedDescription)")
            return nil
        }
    }

    private func parseMetadataEvents() {
        for event in metadataEvents {
            do {
                if let groupInfo = try buildGroupInfo(from: event) {
                    let groupId = groupInfo.groupId
                    groupInfoList[groupId] = groupInfo
                }
            } catch {
                ChatELog("<<GroupHelperUpgradeTask>> \(requestId) Parse metadata failed: \(error.localizedDescription)")
            }
        }
        // Clear metadataEvents
        metadataEvents.removeAll()
    }

    /// Upload group upgrade info
    private func uploadGroupInfo() async throws {
        if groupInfoList.isEmpty {
            ChatILog("<<GroupHelperUpgradeTask>> \(requestId) No group info to upload")
            return
        }
        let params = GroupChatUpgradeRequestParams(
            groupList: Array(groupInfoList.values)
        )
        let response = try await apiService.groupUpgrade(params: params)
        if response.upgradeResult == .success {
            Self.isAllGroupUpgraded[userKeyPair.publicKeyHex] = true
        } else {
            Self.isAllGroupUpgraded[userKeyPair.publicKeyHex] = false
        }
    }

    /// Find the GroupKeyEntity for a groupId
    private func findGroupKey(for groupId: String) -> (entity: GroupKeyEntity, genkey: KeyPair)? {
        if let entity = groupKeyEntities[groupId], let genkey = KeyPair(privateKeyHex: entity.privkey) {
            return (entity, genkey)
        }
        return nil
    }

    /// Parse metadataEvents into GroupInfo
    /// Clear metadataEvents after parsing
    private func buildGroupInfo(from event: GroupMetadataEvent) throws -> GroupChatUpgradeRequestParams.GroupInfo? {
        guard let seed = event.firstValueForTagName(.seed) else {
            throw GroupEventHandlerError.invalidSeed
        }
        guard let owner = event.firstValueForTagName(.owner) else {
            throw GroupEventHandlerError.invalidOwner
        }
        guard let adminSig = event.firstValueForTagName(.sig) else {
            throw GroupEventHandlerError.invalidAdminSig
        }
        // Verify that the event's pubkey and owner match the admin sig
        try verifySignature(adminSig, for: event.pubkey, withPublicKey: owner)

        let groupId = GroupTool.getGroupId(owner: owner, seed: seed)

        // If it already exists, compare times; skip if the new time is earlier than the old one
        if groupInfoList[groupId] != nil {
            ChatILog("<<GroupHelperUpgradeTask>> \(requestId) GroupInfo for groupId: \(groupId) already exists, skip")
            // GroupInfo does not contain createdAt; skip if it already exists
            return nil
        }

        let content = try event.parseContent()

        // Find the matching genkey info in genkeyList
        guard let keyData = findGroupKey(for: groupId) else {
            ChatELog("<<GroupHelperUpgradeTask>> \(requestId) Missing genkey for groupId: \(groupId)")
            return nil
        }

        // Use groupService to create the encrypted metadata parameters
        let _metadata = try GroupHelper.createGroupMetadataParams(
            name: content.name ?? "",
            avatarURL: content.picture,
            notice: content.notice,
            requireReview: content.requiresReview ?? false,
            encryptWith: keyData.genkey
        )

        let metadata = GroupChatUpgradeRequestParams.MetadataUpgradeParams(
            name: _metadata.name,
            picture: _metadata.picture,
            notice: _metadata.notice,
            requireReview: _metadata.requireReview,
            metadataEncryptPubkey: _metadata.metadataEncryptPubkey,
            isDisbanded: content.disbanded ?? false,
            createdAt: event.createdAt
        )

        let groupInfo = GroupChatUpgradeRequestParams.GroupInfo(
            groupId: groupId,
            seed: seed,
            metadata: metadata,
            genkeyVer: keyData.entity.ver
        )
        return groupInfo
    }
}
