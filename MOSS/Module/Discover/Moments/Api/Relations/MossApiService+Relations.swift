//
//  MossApiService+Relations.swift
//  MOSS
//

import MossClientNet

extension MossApiService {
    /// Updates the user's Moments friend relations, including additions and removals
    func updateRelations(friendRelations: [MomentsRelations] = [], blockedRelations: [MomentsRelations] = [], action: MomentsRelationsAction) async throws {
        let api = MossRelationsApi(type: .updateRelations(friendRelations: friendRelations, blockedRelations: blockedRelations, action: action))
        try await execute(api)
    }
}
