//
//  MomentsService+Privacy.swift
//  MOSS
//

import MossClientDB

extension MomentsService {

    var privacyOpr: MomentsPrivacyOpr? {
        return MomentsPrivacyOpr.shared
    }

    func privacyEntity(pubkey: String) -> MomentsPrivacyEntity? {
        return privacyOpr?.findPrivacy(pubkey: pubkey)
    }

    func fetchPrivacySettings(pubkey: String) async -> Bool {
        do {
            let result = try await apiService?.getPrivacySettings(pubkey: pubkey)
            guard let result else {
                return false
            }
            MMILog("MomentsService fetchPrivacySettings success: \(result))")
            let url = URL(string: result.momentsBackgroundUrl)
            let entity = MomentsPrivacyEntity(pubkey: pubkey, backgroundURL: url)
            try privacyOpr?.upsertPrivacy(entity: entity)
            return true
        } catch {
            MMELog("MomentsService fetchPrivacySettings failed error: \(error)")
            return false
        }
    }

    func updateBackgroundImage(with url: URL) async -> Bool {
        do {
            try await apiService?.updatePrivacySettings(momentsBackgroundUrl: url)
            privacyOpr?.updateSelfPrivacy(backgroundURL: url)
            MMILog("MomentsService updateBackgroundImage success")
            return true
        } catch {
            MMELog("MomentsService updateBackgroundImage failed error: \(error)")
            return false
        }
    }
}
