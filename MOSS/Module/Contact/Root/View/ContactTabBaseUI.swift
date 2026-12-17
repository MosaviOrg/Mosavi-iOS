//
//  ContactTabBaseUI.swift
//  MOSS
//

import Foundation

enum ContactTabSectionType {
    case function
    case latin
    case noLatin
    case footer

    var headerHeight: CGFloat {
        switch self {
        case .function, .footer:
            return 0.0
        case .latin, .noLatin:
            return ContactTabBaseUI.UserHeaderHeight
        }
    }
}

struct ContactTabBaseUI {
    static let SearchCellHeight = 54.0
    static let FunctionCellHeight = 54.0
    static let UserCellHeight = 54.0
    static let BlockCellHeight = 12.0
    static let CountCellHeight = 32.0
    static let UserHeaderHeight = 20.0

    static let searchOffset = 8.0
    static let searchHeight = 32.0
    
    static let contentLeftOffset = 16.0
    static let functionIconWH = 38.0
    
    static let userOffset = 16.0
    static let userAvatarWH = 38.0
}
