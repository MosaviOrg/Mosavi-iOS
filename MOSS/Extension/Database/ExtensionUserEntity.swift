//
//  ExtensionUserEntity.swift
//  MOSS
//

import Foundation
import MossNostrKit
import WCDBSwift

struct ExtensionUserGroupInfo: Codable, ColumnJSONCodable {
    let groupId: String
    let alias: String?
}
typealias ExtensionUserGroupInfoMap = [String: ExtensionUserGroupInfo]

final class ExtensionUserEntity: TableCodable {
    static var tableName: String {
        return String(describing: ExtensionUserEntity.self)
    }

    let pubkey: String
    var name: String?
    var alias: String?
    var groupInfoMap: ExtensionUserGroupInfoMap?

    enum CodingKeys: String, CodingTableKey {
        // swiftlint:disable:next nesting
        typealias Root = ExtensionUserEntity
        case pubkey, name, alias
        case groupInfoMap = "group_info_map"

        static let objectRelationalMapping = TableBinding(CodingKeys.self) {
            BindColumnConstraint(pubkey, isPrimary: true)
        }
    }

    init(
        pubkey: String,
        name: String? = nil,
        alias: String? = nil,
        groupInfoMap: ExtensionUserGroupInfoMap? = nil
    ) {
        self.pubkey = pubkey
        self.name = name
        self.alias = alias
        self.groupInfoMap = groupInfoMap
    }
}

extension ExtensionUserEntity {
    func aliasInGroup(id: String) -> String? {
        guard let groupInfoMap = groupInfoMap, let groupInfo = groupInfoMap[id] else {
            return nil
        }
        let alias = groupInfo.alias
        return alias?.isEmpty == false ? alias : nil
    }
}

class ExtensionUserEntityOpr {
    static let shared = ExtensionUserEntityOpr()
    let currentTableName = ExtensionUserEntity.tableName

    private init() {}

    func upsert(entity: ExtensionUserEntity) {
        do {
            try extensionDB?.insertOrReplace(entity, intoTable: currentTableName)
        } catch {
            ExtensionELog("ExtensionUserEntityOpr insert error: \(error)")
        }
    }

    func update(pubkey: String, name: String?, alias: String?) throws {
        try extensionDB?.update(
            table: self.currentTableName,
            on: [ExtensionUserEntity.Properties.name, ExtensionUserEntity.Properties.alias],
            with: [name, alias],
            where: ExtensionUserEntity.Properties.pubkey == pubkey
        )
    }

    func upsert(pubkey: String, groupId: String, alias: String?) {
        let alias = alias?.isEmpty == false ? alias : nil
        do {
            let entity = find(pubkey: pubkey)
            var groupInfoMap = entity?.groupInfoMap ?? ExtensionUserGroupInfoMap()
            if let alias {
                let groupInfo = ExtensionUserGroupInfo(groupId: groupId, alias: alias)
                groupInfoMap[groupId] = groupInfo
            } else {
                groupInfoMap[groupId] = nil
            }

            if let entity {
                let oldAlias = entity.aliasInGroup(id: groupId)
                /* If the old alias equals the new alias, no update is needed */
                if oldAlias == alias {
                    return
                }

                entity.groupInfoMap = groupInfoMap
                try extensionDB?.update(
                    table: currentTableName,
                    on: [ExtensionUserEntity.Properties.groupInfoMap],
                    with: entity,
                    where: ExtensionUserEntity.Properties.pubkey == pubkey
                )
            } else {
                let newEntity = ExtensionUserEntity(pubkey: pubkey)
                newEntity.groupInfoMap = groupInfoMap
                upsert(entity: newEntity)
            }
        } catch {
            ExtensionELog("ExtensionUserEntityOpr update groupInfo error: \(error)")
        }
    }

    func find(pubkey: String) -> ExtensionUserEntity? {
        do {
            let expr = ExtensionUserEntity.Properties.pubkey == pubkey
            let data: ExtensionUserEntity? = try extensionDB?.getObject(
                fromTable: currentTableName,
                where: expr
            )
            return data
        } catch {
            ExtensionELog("ExtensionUserEntityOpr find error: \(error)")
            return nil
        }
    }

    /// Whether the table has no rows. Also `true` when the database is unavailable.
    var isEmpty: Bool {
        do {
            let count = try extensionDB?.getValue(
                on: ExtensionUserEntity.Properties.pubkey.count(),
                fromTable: currentTableName
            )
            return (count?.intValue ?? 0) == 0
        } catch {
            ExtensionELog("ExtensionUserEntityOpr count error: \(error)")
            return true
        }
    }

    /// Finds the display name by pubkey and an optional groupId
    func findUserName(pubkey: String, groupId: String?) -> String {
        guard let entity = find(pubkey: pubkey) else {
            return NostrUtils.shortenPubkey(pubkey)
        }

        // Self alias > Group alias > Name > Shortened pubkey
        if let alias = entity.alias, alias.count > 0 {
            return alias
        }
        if let groupId, let alias = entity.aliasInGroup(id: groupId) {
            return alias
        }
        if let name = entity.name, name.count > 0 {
            return name
        }
        return NostrUtils.shortenPubkey(pubkey)
    }
}
