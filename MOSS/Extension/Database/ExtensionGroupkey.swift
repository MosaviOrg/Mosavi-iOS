//
//  ExtensionGroupkey.swift
//  MOSS
//

import Foundation
import WCDBSwift

final class ExtensionGroupkey: TableCodable {
    static var tableName: String {
        return String(describing: ExtensionGroupkey.self)
    }

    // Group id
    let id: String
    let pubkey: String
    let privkey: String
    /// genkey version
    var ver: Int
    /// Timestamp when the data was stored
    var insertedAt: Int

    enum CodingKeys: String, CodingTableKey {
        // swiftlint:disable:next nesting
        typealias Root = ExtensionGroupkey
        case id, pubkey, privkey
        case ver
        case insertedAt = "inserted_at"

        static let objectRelationalMapping = TableBinding(CodingKeys.self) {
            BindColumnConstraint(pubkey, isPrimary: true)
            BindColumnConstraint(ver, isNotNull: true, defaultTo: 0)
            BindColumnConstraint(insertedAt, isNotNull: true, defaultTo: 0)
            BindIndex(insertedAt.asIndex(orderBy: .descending), namedWith: "_group_key_insertedAt_index")
        }
    }
    init(
        id: String,
        pubkey: String,
        privkey: String,
        ver: Int = 0,
        insertedAt: Int = 0
    ) {
        self.id = id
        self.pubkey = pubkey
        self.privkey = privkey
        self.ver = ver
        self.insertedAt = insertedAt
    }
}

class ExtensionGroupkeyOpr {
    static let shared = ExtensionGroupkeyOpr()
    let currentTableName = ExtensionGroupkey.tableName

    private init() {}

    func insert(keys objects: [ExtensionGroupkey]) {
        if objects.isEmpty {
            return
        }
        do {
            try extensionDBHelper.database?.insertOrReplace(objects, intoTable: currentTableName)
        } catch {
            ExtensionELog("ExtensionGroupkeyOpr insert error: \(error)")
        }
    }

    func find(pubkey: String) -> ExtensionGroupkey? {
        do {
            let data: ExtensionGroupkey? = try extensionDBHelper.database?.getObject(
                fromTable: currentTableName,
                where: ExtensionGroupkey.Properties.pubkey == pubkey
            )
            return data
        } catch {
            ExtensionELog("ExtensionGroupkeyOpr find pubkey error: \(error)")
            return nil
        }
    }

    func findLast() -> ExtensionGroupkey? {
        do {
            let data: ExtensionGroupkey? = try extensionDBHelper.database?.getObject(
                fromTable: currentTableName,
                orderBy: [ExtensionGroupkey.Properties.insertedAt.order(.descending)]
            )
            return data
        } catch {
            ExtensionELog("ExtensionGroupkeyOpr findLast error: \(error)")
            return nil
        }
    }
}
