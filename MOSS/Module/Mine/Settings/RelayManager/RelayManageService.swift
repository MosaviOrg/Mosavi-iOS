//
//  RelayManageService.swift
//  MOSS
//

import Foundation
import MossClientCore
import MossClientRelay
import MossKit
import MossClientNet

private let RelayManageCacheV2Name = "relay_manage_cache_v2"

class RelayManageService: MSService {

    var appDefaultRelaySet: Set<URL> {
        let defaultRelayUrls: [String] = NetworkTool.defaultRelayUrls
        let urls = defaultRelayUrls.compactMap {
            URL(string: $0)
        }
        return Set(urls)
    }

    // MARK: Relay

    private var relayList: RelayManageList?
    /// Initializes the current user's Relay List Cache
    private func initRelayManageCache() {
        let cache = relayManageCache()
        guard let cacheKey = loginUserCacheKey() else { return }

        guard let cacheData = cache.data(forKey: cacheKey) else {
            // Login, but no cache data, init with app default relay
            var items = [RelayManageItem]()
            appDefaultRelaySet.forEach { url in
                let item = RelayManageItem(relayURL: url)
                items.append(item)
            }
            relayList = RelayManageList(pubkey: cacheKey, manageItems: items)
            updateRelayManageCache()
            return
        }

        do {
            let cacheList = try JSONDecoder().decode(RelayManageList.self, from: cacheData)
            relayList = cacheList
        } catch {
            MSLogger.error("RelayManageService cacheData decode error: \(error)", category: .relay)
        }
    }

    /// Updates the current user's Relay List Cache
    private func updateRelayManageCache() {
        let cache = relayManageCache()
        guard let cacheKey = loginUserCacheKey() else { return }

        do {
            let cacheData = try JSONEncoder().encode(relayList)
            cache.setObject(cacheData, forKey: cacheKey)
        } catch {
            MSLogger.error("RelayManageService relayList encode error: \(error)", category: .relay)
        }
    }

    private func _operateRelayItem(with urls: [URL], operating: RelayManageOperation) {
        guard var newItems = relayList?.manageItems else { return }
        defer {
            updateRelayManageCache()
        }
        var usingState = RelayManageItem.RelayItemState.using
        switch operating {
        case .remove:
            usingState = .deleted
            RelayClient.removeRelay(with: urls)
        case .add, .enable:
            usingState = .using
            RelayClient.addRelay(with: urls)
        case .disable:
            usingState = .unused
            RelayClient.removeRelay(with: urls)
        }
        urls.forEach { url in
            if let itemIndex = newItems.firstIndex(where: { item in
                item.relayURL == url
            }) {
                var item = newItems[itemIndex]
                item.usingState = usingState
                newItems[itemIndex] = item
                relayList?.manageItems = newItems
            } else {
                // Add new item if No itemIndex
                let newItem = RelayManageItem(relayURL: url, usingState: usingState)
                relayList?.manageItems.append(newItem)
            }
        }
    }

    /// Relay manage cache key for current login user
    private func loginUserCacheKey() -> String? {
        guard let publicKeyHex = AccountServiceInstance()?.loginPubkey else {
            return nil
        }
        return "Publickey_" + publicKeyHex
    }

    /// Relay manage cache space
    private func relayManageCache() -> KeyValueCache {
        return KeyValueCache(name: RelayManageCacheV2Name)
    }
}

// MARK: - RelayManageServiceProtocol
extension RelayManageService: RelayManageServiceProtocol {

    var currentRelaySet: Set<URL> {
        guard let usingItemURLSet = userRelayManageList?.usingItemURLSet else {
            return appDefaultRelaySet
        }
        return usingItemURLSet
    }

    var userRelayManageList: RelayManageList? {
        return relayList
    }

    func configRelayList() {
        initRelayManageCache()
    }

    func clearRelayList() {
        relayList = nil
    }

    func operateRelayItem(with url: URL, operating: RelayManageOperation) {
        _operateRelayItem(with: [url], operating: operating)
    }

    func onServiceInit() {}
}
