//
//  AppSettings+Remote.swift
//  MOSS
//

extension AppSettings {

    enum ConfigKey: String, CaseIterable {
        case app = "ios_app_config"
        case web = "ios_web_config"

        // Business config
        case chat = "chat_config"
        case call = "call_config"
        case moments = "moments_config"
        case upload = "upload_config"
        case regex = "regex_config"
    }

    typealias RemoteConfig = [String: Any]

    /// Gets the remote config content
    /// - Note: No remote config source is connected, so every setting uses its local default.
    static func remoteConfig(_ key: ConfigKey) -> RemoteConfig {
        return [:]
    }
}

extension AppSettings.RemoteConfig {
    func value<T>(_ key: String) -> T? {
        return self[key] as? T
    }
}
