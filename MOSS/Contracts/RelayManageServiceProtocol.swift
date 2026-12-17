//
//  RelayManageServiceProtocol.swift
//  MOSS
//

import Foundation
import MossKit

/// Relay Management Model
struct RelayManageList: Codable {
    var pubkey: String
    var manageItems: [RelayManageItem]

    var usingItemURLSet: Set<URL> {
        var result = Set<URL>()
        manageItems.forEach { item in
            if item.usingState == .using {
                result.insert(item.relayURL)
            }
        }
        return result
    }

    var unusdItemURLSet: Set<URL> {
        var result = Set<URL>()
        manageItems.forEach { item in
            if item.usingState == .unused {
                result.insert(item.relayURL)
            }
        }
        return result
    }
}

/// Relay Item
struct RelayManageItem: Codable {
    enum RelayItemState: String, Codable {
        case using
        case unused
        case deleted
    }

    var relayURL: URL
    var usingState: RelayItemState = .using

    enum CodingKeys: String, CodingKey {
        case relayURL, usingState
    }
}

enum RelayManageOperation {
    case add
    case remove
    case enable
    case disable
}

/// Service Protocol of relay management
protocol RelayManageServiceProtocol: MSServiceProtocol {

    /// Return current user Relay Set if login
    /// - If not login: return app default Relay Set
    var currentRelaySet: Set<URL> { get }

    /// Current login user Relay Manage list
    /// - If not login: return nil
    var userRelayManageList: RelayManageList? { get }

    /// Config Relay manage cache.
    /// - Not login: Config with app default Relay Set
    /// - Login / Register, In App main tab, config with user Relay Cache
    func configRelayList()

    /// Clean Relay manage cache
    func clearRelayList()

    /// Operate Relay URL (add remove enable disable)
    /// Only valid when user logined
    /// - Parameters:
    ///   - url: Relay URL
    ///   - operating: ``RelayManageOperation``
    func operateRelayItem(with url: URL, operating: RelayManageOperation)
}

@discardableResult
func RelayManageServiceInstance() -> RelayManageServiceProtocol? {
    return ServiceCenter.shared.getServiceInstance(RelayManageServiceProtocol.self)
}
