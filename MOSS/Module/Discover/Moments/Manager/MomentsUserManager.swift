//
//  MomentsUserManager.swift
//  MOSS
//

class MomentsUserManager {
    private let queue = DispatchQueue(label: "com.moss.moments.user.manager")
    private var userModels: [String: MomentsUserModel] = [:]

    func userModel(for pubkey: String) -> MomentsUserModel {
        queue.sync {
            return userModelSync(for: pubkey)
        }
    }

    private func userModelSync(for pubkey: String) -> MomentsUserModel {
        if let model = userModels[pubkey] {
            return model
        } else {
            let newModel = MomentsUserModel(pubkey: pubkey)
            userModels[pubkey] = newModel
            return newModel
        }
    }
}
