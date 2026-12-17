//
//  SearchOperator+User.swift
//  MOSS
//

import MossClientDB
import MossNostrKit

extension SearchOperator {

    /// Search address book users
    public func searchAllContact(_ keyword: String) -> [SearchUser] {
        var result: [SearchUser] = []
        // If the keyword starts with nostr:, strip nostr: before searching
        if let pubkey = try? NostrUtils.parseToPubkey(keyword) {
            // Search by pubkey directly
            if let searchContact = try? searchUserBy(pubkey: pubkey) {
                result.append(searchContact)
            }
        } else {
            // Search nicknames
            if let data = try? userNameFTSOpr.search(keyword: keyword) {
                data.forEach({ pair in
                    let searchContact = SearchUser(metadata: pair.userMetadata, user: pair.contact)
                    result.append(searchContact)
                })
            }
        }
        return result
    }

    public func searchFromBlockedList(_ keyword: String) -> [SearchUser] {
        var result: [SearchUser] = []
        // If the keyword starts with nostr:, strip nostr: before searching
        if let pubkey = try? NostrUtils.parseToPubkey(keyword) {
            // Search by pubkey directly
            if let searchContact = try? searchBlockedBy(pubkey: pubkey) {
                result.append(searchContact)
            }
        } else {
            // Search nicknames
            if let data = try? userNameFTSOpr.searchFromBlockedList(keyword: keyword) {
                data.forEach({ pair in
                    let searchContact = SearchUser(metadata: pair.userMetadata, user: pair.contact)
                    result.append(searchContact)
                })
            }
        }
        return result
    }

    /// Direct public key lookup
    private func searchUserBy(pubkey: String) throws -> SearchUser? {
        if let users = try? userNameFTSOpr.findUser(pubkeys: [pubkey]), let item = users.first {
            let metadata = item.userMetadata
            let contact = item.contact
            return SearchUser(metadata: metadata, user: contact)
        } else {
            return nil
        }
    }

    /// Direct public key lookup for blocked users
    func searchBlockedBy(pubkey: String) throws -> SearchUser? {
        // Fetch the blocklist first, then filter
        let pubkeys: [String] = ContactRelationshipOpr.shared.blockedList()
        if pubkeys.isEmpty {
            return nil
        }
        if pubkeys.contains(pubkey) {
            if let users = try? userNameFTSOpr.findUser(pubkeys: [pubkey]), let item = users.first {
                let metadata = item.userMetadata
                let contact = item.contact
                return SearchUser(metadata: metadata, user: contact)
            } else {
                return nil
            }
        }
        return nil
    }

}
