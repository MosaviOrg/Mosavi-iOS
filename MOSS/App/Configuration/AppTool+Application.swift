//
//  AppTool+Application.swift
//  MOSS
//

import Foundation
import UIKit
import MossNostrKit

extension AppTool {
    enum BuildConfig: String {
        case debug = "Debug"
        case release = "Release"
    }

    static var buildConfig: BuildConfig {
#if DEBUG
        return .debug
#else
        return .release
#endif
    }

    enum Error: Swift.Error {
        case clientKeyNotFound
    }

    /// Gets the client key set in AppConfig
    static func getClientKey() throws -> KeyPair {
        let clientKey = AppConfig.shared.clientKey
        guard let clientKeyPair = KeyPair(privateKeyHex: clientKey) else {
            throw Error.clientKeyNotFound
        }
        return clientKeyPair
    }

    /// APP DeviceID, a random identifier generated on first use and kept for the app installation
    static let deviceID: String = {
        let key = "AppTool.deviceID"
        if let deviceID = UserDefaults.standard.string(forKey: key) {
            return deviceID
        }
        let deviceID = UUID().uuidString.lowercased()
        UserDefaults.standard.set(deviceID, forKey: key)
        return deviceID
    }()

    @available(iOSApplicationExtension, unavailable)
    static func gotoAppStore(url urlString: String? = nil) {
        var targetURL: URL?

        if let urlString, let url = URL(string: urlString) {
            targetURL = url
        } else {
            targetURL = URL(string: AppConfig.shared.appStoreURL)
        }
        if let targetURL {
            UIApplication.shared.open(targetURL, options: [:], completionHandler: nil)
        }
    }

}
