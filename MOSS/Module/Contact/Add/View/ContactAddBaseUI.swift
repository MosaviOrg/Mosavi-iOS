//
//  ContactAddBaseUI.swift
//  MOSS
//

import Foundation

enum ContactAddCellType: CaseIterable {
    case search
    case pubkey
    case scanQRCode
    
    var cellClass: UITableViewCell.Type {
        switch self {
        case .search:
            return ContactAddSearchCell.self
        case .pubkey:
            return ContactAddPubkeyCell.self
        case .scanQRCode:
            return ContactAddFunctionCell.self
        }
    }
    
    var cellIdentifier: String {
        switch self {
        case .search:
            return ContactAddSearchCell.cellIdentifier
        case .pubkey:
            return ContactAddPubkeyCell.cellIdentifier
        case .scanQRCode:
            return ContactAddFunctionCell.cellIdentifier
        }
    }
    
    var cellHeight: CGFloat {
        switch self {
        case .search:
            return ContactAddBaseUI.SearchCellHeight
        case .pubkey:
            return ContactAddBaseUI.PubKeyCellHeight
        case .scanQRCode:
            return ContactAddBaseUI.FunctionCellHeight
        }
    }
    
    var functionIcon: UIImage? {
        switch self {
        case .scanQRCode:
            return .contactAddScan
        default:
            return nil
        }
    }
    
    var functionTitle: String? {
        switch self {
        case .scanQRCode:
            return "contact_tab_scan_qr_code".localized
        default:
            return nil
        }
    }
}

struct ContactAddBaseUI {
    static let SearchCellHeight = 50.0
    static let PubKeyCellHeight = 78.0
    static let FunctionCellHeight = 54.0
    
    static let searchLROffset = 8.0
    static let searchHeight = 32.0
    
    static let pubkeyLROffset = 16.0
    static let pubkeyTBOffset = 8.0
    static let pubkeyButtonWH = 40.0
    
    static let functionLROffset = 16.0
    static let functionIconWH = 38.0
    static let functionArrowWH = 24.0
}
