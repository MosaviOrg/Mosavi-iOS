//
//  SettingsRelayBaseUI.swift
//  MOSS
//

import Foundation

enum SettingsRelayCellType: CaseIterable {
    case add
    
    case title
    case titleHeader
    
    case info
    case infoHeader
    case infoFooter
    case infoSeparator
    
    var cellHeight: CGFloat {
        switch self {
        case .add:
            return SettingsRelayBaseUI.AddCellHeight
        case .title:
            return SettingsRelayBaseUI.TitleCellHeight
        case .titleHeader:
            return SettingsRelayBaseUI.TitleCellHeaderHeight
        case .info:
            return SettingsRelayBaseUI.InfoCellHeight
        case .infoHeader, .infoFooter:
            return SettingsRelayBaseUI.InfoCellHeaderHeight
        case .infoSeparator:
            return SettingsRelayBaseUI.InfoCellSeparatorHeight
        }
    }
    
    var cellClass: UITableViewCell.Type {
        switch self {
        case .add:
            return SettingsRelayAddCell.self
        case .title:
            return SettingsRelayTitleCell.self
        case .titleHeader:
            return UITableViewCell.self
        case .info:
            return SettingsRelayInfoCell.self
        case .infoHeader, .infoFooter, .infoSeparator:
            return SettingsRelayInfoSeparatorCell.self
        }
    }
    
    var cellIdentifier: String {
        switch self {
        case .add:
            return SettingsRelayAddCell.cellIdentifier
        case .title:
            return SettingsRelayTitleCell.cellIdentifier
        case .titleHeader:
            return "SettingsRelayTitleHeaderFooter"
        case .info:
            return SettingsRelayInfoCell.cellIdentifier
        case .infoHeader, .infoFooter, .infoSeparator:
            return SettingsRelayInfoSeparatorCell.cellIdentifier
        }
    }
    
}

struct SettingsRelayBaseUI {
    static let AddCellHeight = 54.0
    
    static let TitleCellHeaderHeight = 8.0
    static let TitleCellHeight = 44.0
    
    static let InfoCellHeaderHeight = 16.0
    static let InfoCellSeparatorHeight = 10.0
    static let InfoCellHeight = 24.0
    
    static let LRPadding = 16.0
    static let IconWH = 24.0
}
