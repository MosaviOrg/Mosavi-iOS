//
//  ExtensionService+User.swift
//  MOSS
//

extension ExtensionService {
    func upsert(pubkey: String, name: String?, alias: String?) {
        let name = name?.isEmpty == false ? name : nil
        let alias = alias?.isEmpty == false ? alias : nil
        do {
            try extensionDB?.run(transaction: { _ in
                let entity = ExtensionUserEntityOpr.shared.find(pubkey: pubkey)

                if entity != nil {
                    try ExtensionUserEntityOpr.shared.update(pubkey: pubkey, name: name, alias: alias)
                } else {
                    let newEntity = ExtensionUserEntity(pubkey: pubkey, name: name, alias: alias)
                    ExtensionUserEntityOpr.shared.upsert(entity: newEntity)
                }
            })
        } catch {
            ExtensionELog("ExtensionUserEntityOpr upsert error: \(error)")
        }
    }

    /// - Parameters:
    ///   - groupId: group id
    ///   - aliasData: [[pubkey, alias]]
    func upsert(groupId: String, aliasData: [[String]]) {
        if aliasData.isEmpty {
            return 
        }
        do {
            try extensionDB?.run(transaction: { _ in
                for item in aliasData {
                    let pubkey = item[0]
                    let alias = item[1]
                    ExtensionUserEntityOpr.shared.upsert(pubkey: pubkey, groupId: groupId, alias: alias)
                }
            })
        } catch {
            ExtensionELog("ExtensionService upsert group alias error: \(error)")
        }
    }

    /// Batch update
    func batchUpsert(entities: [ExtensionUserEntity]) {
        do {
            try extensionDB?.run(transaction: { _ in
                for item in entities {
                    ExtensionUserEntityOpr.shared.upsert(entity: item)
                }
            })
        } catch {
            ExtensionELog("ExtensionService upsert user name error: \(error)")
        }
    }
}
