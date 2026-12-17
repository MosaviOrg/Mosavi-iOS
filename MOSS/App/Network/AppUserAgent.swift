//
//  AppUserAgent.swift
//  MOSS
//

import CrowdinSDK
import Foundation
import MossKit
import UIKit

/// Builds the app's User-Agent and provides thread-safe reads of the foreground/background state.
class AppUserAgent {
    private static let applicationStateLock = NSLock()
    private static var _applicationIsActive = false

    static func updateApplicationActiveState(_ isActive: Bool) {
        applicationStateLock.lock()
        defer { applicationStateLock.unlock() }
        _applicationIsActive = isActive
    }

    private static var applicationIsActive: Bool {
        applicationStateLock.lock()
        defer { applicationStateLock.unlock() }
        return _applicationIsActive
    }

    static var value: String {
        let appVersion = UIApplication.versionName() ?? "Unknown"
        let bundleVersion = UIApplication.bundleVersion() ?? "Unknown"
        let osName = "ios"
        let osVersion = UIDevice.current.systemVersion
        let deviceName = UIDevice.deviceModelName()

        let screenWidth = Int(UIScreen.main.nativeBounds.width)
        let screenHeight = Int(UIScreen.main.nativeBounds.height)
        let resolution = "\(screenWidth)*\(screenHeight)"
        let lng = CrowdinSDK.currentLocalization ?? "Unknown"
        let appName = AppTool.appName
        let buildConfig = AppTool.buildConfig
        let isForeground = applicationIsActive ? 1 : 0

        let uaArray = [
            "Version/\(appVersion)",
            "Build/\(bundleVersion)",
            "OS/\(osName)",
            "OSVersion/\(osVersion)",
            "Device/\(deviceName)",
            "Resolution/\(resolution)",
            // Remote environment config was removed; the field is kept to preserve the User-Agent format.
            "Env/0",
            "Language/\(lng)",
            "AppName/\(appName)",
            "BuildConfig/\(buildConfig)",
            // Only the production environment is supported; the field is kept to preserve the User-Agent format.
            "Environment/prod",
            "isForeground/\(isForeground)"
        ]

        let userAgent = uaArray.joined(separator: " ")

        return userAgent
    }
}
