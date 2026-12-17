//
//  LanguageCellType.swift
//  MOSS
//

import Foundation

enum LanguageCellType: String, CaseIterable {
    case en = "en"
    case zh_Hans = "zh-Hans"
    case zh_Hant = "zh-Hant"
    case ja = "ja"
    case ru = "ru"
    case ms = "ms"
    case th = "th"

    var cellTitle: String {
        switch self {
        case .en:
            return "English"
        case .zh_Hans:
            return "简体中文"
        case .zh_Hant:
            return "繁體中文"
        case .ja:
            return "日本語"
        case .ru:
            return "Русский"
        case .ms:
            return "Bahasa Melayu"
        case .th:
            return "ไทย"
        }
    }
    
    var hiddenSeparator: Bool {
        return self == .zh_Hant
    }
}
