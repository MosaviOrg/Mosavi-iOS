//
//  RelayUrls+Test.swift
//  MOSSTests
//

import Foundation

class RelayUrls {
    let urls: Set<URL>
    let damus = URL(string: "wss://relay.damus.io/")!
    let nos = URL(string: "wss://nos.lol/")!
    init() {
        let relays = [
            "wss://nos.lol/",
            "wss://relay.nostr.band/",
            "wss://relay.damus.io/",
            "wss://nostr.wine/"
        ]
        var urls = Set<URL>()
        for relay in relays {
            urls.insert(URL(string: relay)!)
        }
        self.urls = urls
    }
}
