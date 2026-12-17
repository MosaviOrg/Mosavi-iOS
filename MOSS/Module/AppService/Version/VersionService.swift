//
//  VersionService.swift
//  MOSS
//

import MossClientCore
import MossKit
import MossNostrKit

/// App version update prompt service
class VersionService {
    static let shared = VersionService()

    var lastCheckTime: Int?

    private init() {
        appStatusListener.addDelegate(self)
        addObservers()
    }

    func register() {
        // do nothing
    }

    // MARK: - Device Related

    /// Device level; called after the app launches
    func configDevice() {
        let lastVersion = lastDeviceVersion ?? "0.0.0"
        let currentVersion = UIApplication.versionName() ?? "0.0.0"
        APPILog("VersionService config, device lastVersion: \(lastVersion), currentVersion: \(currentVersion)")
        // Record the current version
        updateLastDeviceVersionToCurrent()
        if lastVersion != currentVersion {
            handleVersionChangedForDevice(lastVersion: lastVersion, currentVersion: currentVersion)
        }
    }

    func handleVersionChangedForDevice(lastVersion: String, currentVersion: String) {
        if lastVersion.compare("1.8.0", options: .numeric) == .orderedAscending {
            performDeviceMigrationLessThan173Version()
        }
    }

    // MARK: - User Related

    /// User level; called after app launch and after the account state changes
    func configUser(old: KeyPair?, new: KeyPair?) {
        if let new {
            let pubkey = new.publicKeyHex
            let lastVersion = getLastVersion(for: pubkey) ?? "0.0.0"
            let currentVersion = UIApplication.versionName() ?? "0.0.0"
            APPILog("VersionService config user, new pubkey: \(pubkey), lastVersion: \(lastVersion), currentVersion: \(currentVersion)")
            // Record the current version
            updateLastVersionToCurrent(for: pubkey)
            if lastVersion == "0.0.0" {
                // On a fresh install, no upgrade migration is needed
                return
            }
            // The versions differ, so run the upgrade logic
            if lastVersion != currentVersion {
                handleVersionChanged(keyPair: new, lastVersion: lastVersion, currentVersion: currentVersion)
                migrateIncompatibleMessages(keyPair: new)
            }
        }
    }

    /// Handles the migration logic after a version change, based on the last and current versions
    /// - Important: This method runs only once after a version change
    private func handleVersionChanged(keyPair: KeyPair, lastVersion: String, currentVersion: String) {
        if lastVersion.compare("1.5.2", options: .numeric) == .orderedAscending {
            performMigrationLessThan152Version(keyPair: keyPair)
        }
        if lastVersion.compare("1.7.0", options: .numeric) == .orderedAscending {
            performMigrationLessThan170Version(keyPair: keyPair)
        }
    }
}
