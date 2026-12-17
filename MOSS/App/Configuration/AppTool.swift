//
//  AppTool.swift
//  MOSS
//

import Foundation

/// App information shared by the main application and its extensions.
class AppTool {
    /// App name, used for the callback scheme, User-Agent and crash report version identifier.
    static let appName = "Mosavi"

    /// The callback scheme matches the name registered in Info.plist.
    static var urlScheme: String {
        return appName
    }

    /// Resource loading animation; the file is still maintained by the main project.
    static var resourceLoadingAnimationFilePath: String {
        let filePath: String! = Bundle.main.path(forResource: "resource_loading", ofType: "json")
        return filePath
    }
}
