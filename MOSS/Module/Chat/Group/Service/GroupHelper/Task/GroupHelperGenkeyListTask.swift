//
//  GroupHelperGenkeyListTask.swift
//  MOSS
//

import MossClientDB
import MossClientRelay
import Foundation
import MossNostrKit

/// Paginated request task for the group Genkey list
final class GroupHelperGenkeyListTask: GroupHelperTask {
    private let groupList: [GroupChatPaginatedRequestParams.GroupInfo]
    private var isFirstLogin = false

    init(userKeyPair: KeyPair, requestId: String = UUID().uuidString, groupList: [GroupChatPaginatedRequestParams.GroupInfo]) {
        self.groupList = groupList
        // Check whether the current user is logging in for the first time
        // On first login, sinceOfDenseFetchMessage does not exist
        let sinceOfDenseFetchMessage: Int? = SettingsOpr.shared.findByName(name: .sinceOfDenseFetchMessage)
        if sinceOfDenseFetchMessage == nil {
            isFirstLogin = true
        }
        super.init(userKeyPair: userKeyPair, requestId: requestId)
    }

    /// Run paginated requests until all data is fetched
    override func execute() async throws {
        var currentIndex: String?
        var isFirstPage = true

        repeat {
            let response = try await apiService.groupGenkeyList(requestId: requestId, index: currentIndex, info: isFirstPage ? groupList : nil)

            let genkeyList = response.genkeyList
            ChatILog("<<GroupHelperGenkeyListTask>> Fetched \(genkeyList.count) genkeys for requestID: \(requestId), index: \(String(describing: currentIndex))")

            do {
                let entities = genkeyList.compactMap { try? generateEntity($0) }
                try GroupKeyOpr.shared.insert(entities)
            } catch {
                ChatELog("<<GroupHelperGenkeyListTask>> Insert genkey entities error: \(error.localizedDescription)")
            }

            // Update the index
            currentIndex = response.index
            isFirstPage = false

        } while currentIndex != nil
    }

    private func generateEntity(_ item: GroupChatGenkeyInfo) throws -> GroupKeyEntity {
        let entity = try GroupHelper.generateKeyEntity(
            groupId: item.groupId,
            keyPair: userKeyPair,
            encryptedKey: item.encryptedKey,
            encryptPubkey: item.encryptPubkey,
            genkeyVer: item.genkeyVer
        )
        // On first login, set insertedAt to 0
        // This distinguishes genkeys bulk-inserted on first login from those inserted during normal use afterwards
        // It makes it easier to query newly added genkeys later
        if isFirstLogin {
            entity.insertedAt = 0
        }
        return entity
    }
}
