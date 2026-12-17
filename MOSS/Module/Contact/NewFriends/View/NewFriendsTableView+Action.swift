//
//  NewFriendsTableView+Action.swift
//  MOSS
//

import MossClientDB
import Foundation

extension NewFriendsTableView {
    func enterUserProfilePage(applyEntity: ContactApplyEntity) {
        ContactServiceInstance()?.pushContactProfile(with: applyEntity.pubkey)
    }
}
