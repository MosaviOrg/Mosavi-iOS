//
//  MossApiResponse+Relations.swift
//  MOSS
//

/// Friend relation
struct MomentsRelations: Codable {
    let pubkey: String
    /// Millisecond timestamp
    let updatedAt: Int64
}

enum MomentsRelationsAction: String, Codable {
    case upsert
    case delete
}

struct UpdateRelationsParams: Codable {
    let friendRelations: [MomentsRelations]
    let blockRelations: [MomentsRelations]
    let method: MomentsRelationsAction
}
