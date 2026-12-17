//
//  PushApiRequest.swift
//  MOSS
//

public struct UpsertUserProfileParams: Codable {
    let apnsToken: String
    var voipToken: String?
    var fcmToken: String?
}

public struct DeleteTokenParams: Codable {
    var apnsToken: String?
    var voipToken: String?
    var fcmToken: String?
}
