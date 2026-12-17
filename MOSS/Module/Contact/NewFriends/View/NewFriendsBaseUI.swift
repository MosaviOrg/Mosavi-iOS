//
//  NewFriendsBaseUI.swift
//  MOSS
//

import Foundation

enum NewFriendsCellType: CaseIterable {
    case search
    case tabbar
    case user
    
    var cellClass: UITableViewCell.Type {
        switch self {
        case .search:
            return NewFriendsSearchCell.self
        case .tabbar:
            return NewFriendsTabBarCell.self
        case .user:
            return NewFriendsUserCell.self
        }
    }
    
    var cellIdentifier: String {
        switch self {
        case .search:
            return NewFriendsSearchCell.cellIdentifier
        case .tabbar:
            return NewFriendsTabBarCell.cellIdentifier
        case .user:
            return NewFriendsUserCell.cellIdentifier
        }
    }
    
    var cellHeight: CGFloat {
        switch self {
        case .search:
            return NewFriendsBaseUI.SearchCellHeight
        case .tabbar:
            return NewFriendsBaseUI.TabBarCellHeight
        case .user:
            return NewFriendsBaseUI.UserCellHeight
        }
    }
}

enum NewFriendsHeaderType: CaseIterable {
    case recent
    case ago
    
    var headerClass: UITableViewHeaderFooterView.Type {
        return NewFriendsTimeHeaderView.self
    }
    
    var headerIdentifier: String {
        return NewFriendsTimeHeaderView.headerIdentifier
    }
    
    var headerHeight: CGFloat {
        return NewFriendsBaseUI.TimeHeaderHeight
    }
    
    var cellHeight: CGFloat {
        return NewFriendsBaseUI.UserCellHeight
    }
    
    var cellIdentifier: String {
        return NewFriendsUserCell.cellIdentifier
    }
    
    var headerTitle: String {
        switch self {
        case .recent:
            return "recently_sector".localized
        case .ago:
            return "overdays_sector".localized
        }
    }
}

enum NewFriendsTabBarType {
    case selfApp
    case otherApp
    
    static let normalColor: UIColor = .textColorPlaceholder
    static let selectedColor: UIColor = .textColorSecondary
    
    var barTitle: String {
        switch self {
        case .selfApp:
            return "friend_request_tab".localized
        case .otherApp:
            return "other_app_tab".localized
        }
    }
}

struct NewFriendsBaseUI {
    static let SearchCellHeight = 54.0
    static let TabBarCellHeight = 0.0
    static let UserCellHeight = 54.0
    static let TimeHeaderHeight = 28.0
    
    static let searchLROffset = 8.0
    static let searchHeight = 32.0
    
    static let tabBarOffset = 40.0
    static let tabBarLineHeight = 3.0
    
    static let timeLROffset = 16.0
    
    static let userOffset = 16.0
    static let userAvatarWH = 38.0
    static let userIconWH = 20.0
}
