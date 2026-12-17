//
//  ExtensionBase.swift
//  MOSS
//

import Foundation
import MossClientCore

/// App Group shared by the app and its extensions, injected from `APP_GROUP_IDENTIFIER` in `Config/Base.xcconfig` via Info.plist.
let GROUP_NAME = Bundle.main.object(forInfoDictionaryKey: "AppGroupIdentifier") as? String ?? ""

func ExtensionILog(_ str: String) {
    MSLogger.info("\(str)", category: .extension)
}

func ExtensionELog(_ str: String) {
    MSLogger.error("\(str)", category: .extension)
}
