//
//  MossApiResponse+BurnAfterRead.swift
//  MOSS
//

struct BurnAfterReadParameters: Codable {
    let id: String
    let burnAt: Int64
}

struct BARSettingsParameters: Codable {
    let chatId: String
    let type: String
    let ttlSecs: Int
}

struct BurnAfterReadResponse: Codable {
    let results: [BurnAfterReadResponseData]?
}

struct BurnAfterReadResponseData: Codable {
    let id: String
    let burnAt: Int64?
    let state: BurnAfterReadState
}

enum BurnAfterReadState: String, Codable {
    case unread
    case read
    case expired
}
