//
//  ContactTabTableView+Action.swift
//  MOSS
//

import MossClientDB
import Foundation

extension ContactTabTableView {
    func enterSearchPage() {
        SearchServiceInstance()?.pushSearchAllPage()
    }

    func enterNewFriendsPage() {
        ContactServiceInstance()?.pushNewFriends()
    }

    func enterGroupChatsPage() {
        let config = PresentGroupListConfiguration(enterFrom: .contactTab)
        ContactServiceInstance()?.presentGroupList(config: config)
    }

    func enterChannelChatsPage() {
        let config = PresentChannelListConfiguration(enterFrom: .contactTab)
        ContactServiceInstance()?.presentChannelList(config: config)
    }

    func enterProfilePage(contact: ContactEntity) {
        if let teamEntity = manager?.teamEntity, contact.pubkey == teamEntity.id {
            ContactServiceInstance()?.pushTeamProfile(with: teamEntity)
        } else {
            ContactServiceInstance()?.pushContactProfile(with: contact.pubkey)
        }
    }
}
