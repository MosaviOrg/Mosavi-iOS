//
//  AppConfig.swift
//  MOSS
//

import Foundation
import MossClientCore

/// Service domains and keys, read from `AppConfig.plist` at launch.
/// Missing files or fields yield empty values.
struct AppConfig {
    static let shared = AppConfig()

    /// Business and resource entry domain.
    let baseDomain: String
    /// HTTP API auth key.
    let apiKey: String
    /// Client private key (hex) used for groups and similar features.
    let clientKey: String
    /// Server public key used by the voice call message relay service.
    let relayServiceServerPubkey: String
    /// Hex salt used for file encryption key derivation; file uploads fail when empty.
    let encryptedFileSalt: String?
    /// Distribution Hash for Crowdin OTA translations; Crowdin is disabled when empty.
    let crowdinDistributionHash: String
    /// Decryption key for the message version rules file; when empty, rules are not loaded and the default config is used.
    let messageVersionRulesDecryptKey: String
    /// Default App Store page of the app; when empty, no fallback page is opened.
    let appStoreURL: String

    private init() {
        let values = Self.loadValues()
        baseDomain = values["baseDomain"] ?? ""
        apiKey = values["apiKey"] ?? ""
        clientKey = values["clientKey"] ?? ""
        relayServiceServerPubkey = values["relayServiceServerPubkey"] ?? ""
        encryptedFileSalt = values["encryptedFileSalt"].flatMap { $0.isEmpty ? nil : $0 }
        crowdinDistributionHash = values["crowdinDistributionHash"] ?? ""
        messageVersionRulesDecryptKey = values["messageVersionRulesDecryptKey"] ?? ""
        appStoreURL = values["appStoreURL"] ?? ""
    }

    // MARK: - URL

    /// Business HTTP base URL; returns an empty string when the domain is missing.
    var baseURL: String {
        return baseDomain.isEmpty ? "" : "https://\(baseDomain)"
    }

    /// Call WebSocket URL.
    var chatCallURL: String {
        return baseDomain.isEmpty ? "" : "wss://\(baseDomain)/chat-call/ws"
    }

    /// Default relay URL.
    var defaultRelayURLs: [String] {
        return baseDomain.isEmpty ? [] : ["wss://\(baseDomain)/v2/ws"]
    }

    // MARK: - Private

    private static func loadValues() -> [String: String] {
        guard let url = Bundle.main.url(forResource: "AppConfig", withExtension: "plist"),
              let data = try? Data(contentsOf: url),
              let plist = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: String]
        else {
            MSLogger.error("AppConfig: missing AppConfig.plist values")
            return [:]
        }
        return plist
    }
}
