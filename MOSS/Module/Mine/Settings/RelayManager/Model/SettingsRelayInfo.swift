//
//  SettingsRelayInfo.swift
//  MOSS
//

import Foundation
import MossNostrKit
import MossNostrKitRelay

struct SettingsRelayInfo {
    enum RelayUsingState {
        case using
        case unused
    }
    
    let relayURL: URL
    
    var usingState: RelayUsingState = .using
    
    var connectState: Relay.State = .notConnected
    
    var speed: Int?  // in ms
}

extension SettingsRelayInfo: Hashable {
    func hash(into hasher: inout Hasher) {
        hasher.combine(relayURL)
    }
}
