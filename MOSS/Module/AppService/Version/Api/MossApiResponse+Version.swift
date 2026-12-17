//
//  MossApiResponse+Version.swift
//  MOSS
//

// Data Model
struct VersionUpgradeData: Codable {
    var version: String
    var forcedUpdate: Bool
    var noticeMaxTimes: Int
    var noticeTitle: String
    var noticeContent: [String]
    var apkURL: String
    var apkURLOrigin: String
    var androidURL: String
    var iosURL: String

    enum CodingKeys: String, CodingKey {
        case version
        case forcedUpdate = "forced_update"
        case noticeMaxTimes = "notice_max_times"
        case noticeTitle = "notice_title"
        case noticeContent = "notice_content"
        case apkURL = "apk_url"
        case apkURLOrigin = "apk_url_origin"
        case androidURL = "android_url"
        case iosURL = "ios_url"
    }
}
