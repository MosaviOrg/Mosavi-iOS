//
//  AppDelegate+SDK.swift
//  MOSS
//

import Foundation
import MossClientCore
import MossClientDB
import MossClientUI
import CrowdinSDK

// MARK: - ClientUI

extension AppDelegate {
    func configureClientUI() {
        ClientUIEnvironment.isDarkInterfaceStyleProvider = {
            SettingsServiceInstance.isDarkInterfaceStyle
        }
        ClientUIEnvironment.languageCodeProvider = {
            SettingsServiceInstance.appLanguage
        }
        ClientUIEnvironment.webExternalPathExtensionsProvider = {
            AppSettings.Web.externalPathExtensions
        }
        ClientUIEnvironment.canOpenCamera = {
            ChatCallServiceInstance.checkInCalling() != true
        }
    }
}

// MARK: - Database

extension AppDelegate {
    /// The app only injects the database encryption switch and error monitoring reporting.
    /// Must be configured before the user database is initialized.
    func configureDatabaseEnvironment() {
        DatabaseEnvironment.configure(
            shouldEnableCipher: true,
            errorReporter: { error in
                MSLogger.error("Database error: \(error)")
            }
        )
    }
}

// MARK: - Crowdin

// CrowdinSDK configuration
// https://github.com/crowdin/mobile-sdk-ios/blob/master/ObjCExample/CrowdinSDK/AppDelegate.m
extension AppDelegate {
    var enableSDKDebug: Bool {
        if ProcessInfo.processInfo.environment["ENABLE_SDK_DEBUG"] == "1" {
            return true
        }
        return false
    }

    /// Use when app launch
    func initCrowdinSDK() {
        guard !AppConfig.shared.crowdinDistributionHash.isEmpty else {
            APPILog("CrowdinSDK initialization skipped because Distribution Hash is missing")
            return
        }
        updateLanguage {
            APPILog("CrowdinSDK initCrowdinSDK")
        }
        CrowdinSDK.setOnLogCallback { logMessage in
            APPILog("CrowdinSDK LOG MESSAGE - \(logMessage)")
        }
    }

    /// Use when settings changed
    func updateLanguage(completion: @escaping () -> Void) {
        let distributionHash = AppConfig.shared.crowdinDistributionHash
        guard !distributionHash.isEmpty else {
            completion()
            return
        }
        let sourceLanguage = SettingsServiceInstance.appLanguage
        let crowdinProviderConfig = CrowdinProviderConfig(hashString: distributionHash,
                                                          sourceLanguage: sourceLanguage)
        let crowdinSDKConfig = CrowdinSDKConfig.config()
            .with(crowdinProviderConfig: crowdinProviderConfig)
            .with(debugEnabled: enableSDKDebug)
            .with(hotReloadEnabled: true)
        CrowdinSDK.startWithConfig(crowdinSDKConfig, completion: completion)
    }
}
