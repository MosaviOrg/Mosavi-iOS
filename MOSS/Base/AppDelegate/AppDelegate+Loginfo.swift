//
//  AppDelegate+Loginfo.swift
//  MOSS
//

import Foundation
import MossNostrKit

/// Logs app info
extension AppDelegate {
    func logAppInfo() {
        logAppVersion()
        logUserKey()
    }
    private func logAppVersion() {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String
        APPILog("App version: \(version ?? "")(\(build ?? ""))")
    }
    private func logUserKey() {
        if let keyPair = AccountServiceInstance()?.keyPair {
            APPILog("User pubkey: \(keyPair.npub)")
        } else {
            APPILog("User pubkey: nil")
        }
    }
}
