//
//  ExtensionSettingsEntity.swift
//  MOSS
//

import WCDBSwift
import MossKitExtension

/// SettingsEntiy key
/// - Usage: extension this struct and define static var property
struct ExtensionSettingsEntityName: Equatable {
    var rawValue: String

    static func registerName(_ rawValue: String) -> Self {
        return Self.init(rawValue: rawValue)
    }
}

final class ExtensionSettingsEntity: TableCodable {
    static var tableName: String {
        return String(describing: ExtensionSettingsEntity.self)
    }

    let name: String
    var value: String?

    enum CodingKeys: String, CodingTableKey {
        // swiftlint:disable:next nesting
        typealias Root = ExtensionSettingsEntity
        case name
        case value
        static let objectRelationalMapping = TableBinding(CodingKeys.self) {
            BindColumnConstraint(name, isPrimary: true)
        }
    }

    init(name: String, value: String?) {
        self.name = name
        self.value = value
    }
}

class ExtensionSettingsEntityOpr {
    static let shared = ExtensionSettingsEntityOpr()
    let currentTableName = ExtensionSettingsEntity.tableName

    private init() {}

    /// Add or update settings
    func upsert<T: Encodable>(name: ExtensionSettingsEntityName, value: T) throws {
        if let stringValue = value.toJsonString() {
            let object = ExtensionSettingsEntity(name: name.rawValue, value: stringValue)
            try extensionDB?.insertOrReplace(object, intoTable: currentTableName)
        }
    }

    func findByName<T: Decodable>(name: ExtensionSettingsEntityName) -> T? {
        let condition = ExtensionSettingsEntity.Properties.name == name.rawValue
        let data: ExtensionSettingsEntity? = try? extensionDB?.getObject(fromTable: currentTableName, where: condition)
        if let stringValue = data?.value {
            return try? stringValue.parse(to: T.self)
        }
        return nil
    }
}
