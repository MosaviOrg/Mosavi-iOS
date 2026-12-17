//
//  VersionService+LessThan170.swift
//  MOSS
//

import MossClientDB
import MossNostrKit

extension VersionService {
    func performMigrationLessThan170Version(keyPair: KeyPair) {
        DispatchQueue.global(qos: .utility).async {
            // Run migrations for versions before 1.7.0 here
            Self.copyUserNamesIntoExtensionDB()
        }
    }

    /// Copies the user name and alias data in UserMetadata
    /// and the group alias info
    /// into the ExtensionUserEntity table.
    /// Also used to refill the extension database after it is rebuilt.
    static func copyUserNamesIntoExtensionDB() {
        let batchSize = 50
        let allEntities = UserMetadataOpr.shared.findAll()
        let totalCount = allEntities.count

        guard totalCount > 0 else { return }

        // Process in batches
        for batchIndex in stride(from: 0, to: totalCount, by: batchSize) {
            let endIndex = min(batchIndex + batchSize, totalCount)
            let batchEntities = Array(allEntities[batchIndex..<endIndex])

            var exEntities: [ExtensionUserEntity] = []

            for entity in batchEntities {
                let groupMemberEntities = GroupMemberOpr.shared.find(pubkey: entity.pubkey)

                let exEntity = ExtensionUserEntity(
                    pubkey: entity.pubkey,
                    name: entity.userName,
                    alias: entity.userAlias
                )
                var groupInfoMap: ExtensionUserGroupInfoMap = [:]
                for memberInfo in groupMemberEntities {
                    if let alias = memberInfo.alias, !alias.isEmpty {
                        let info = ExtensionUserGroupInfo(groupId: memberInfo.id, alias: memberInfo.alias)
                        groupInfoMap[memberInfo.id] = info
                    }
                }
                if !groupInfoMap.isEmpty {
                    exEntity.groupInfoMap = groupInfoMap
                }

                exEntities.append(exEntity)
            }

            // Batch insert
            extensionService.batchUpsert(entities: exEntities)
        }
    }
}
