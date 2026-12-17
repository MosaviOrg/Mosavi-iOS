//
//  ContactServiceProtocol.swift
//  MOSS
//

import MossClientDB
import Foundation
import MossKit

protocol ContactServiceProtocol: MSServiceProtocol {

    /// New friend badge number, manager in ``ContactManager``
    var newFriendBadgeCount: Int { get set }

    /// Push contact add page
    func pushContactAdd()

    /// Push NewFriends page
    func pushNewFriends()

    /// Check and push send request page
    /// - Do nothing if self is already front user contact
    /// - Auto add contact if front user is already my contact
    /// - Push send request page in other situation
    func checkAndPushSendRequest(with pubkey: String)

    /// Check and send request to pubkey user
    /// Only valid when other user delete me
    func checkAndSendRequest(with pubkey: String)

    /// Present contact list VC
    @discardableResult
    func presentContactList(config: PresentContactListConfiguration) -> ContactServicePresentResult

    /// Present group list VC
    @discardableResult
    func presentGroupList(config: PresentGroupListConfiguration) -> ContactServicePresentResult

    /// Present channel list VC
    @discardableResult
    func presentChannelList(config: PresentChannelListConfiguration) -> ContactServicePresentResult

    // MARK: Profile

    /// Push contact profile page.
    /// - May failed if not find user in database
    /// - Parameter pubkey: user pubkey Hex String
    func pushContactProfile(with pubkeyHex: String)

    /// Push contact profile page
    func pushContactProfile(with configuration: PushContactProfileConfiguration)

    /// Push contact profile page
    func pushContactProfile(with userEntity: UserMetadataEntity)

    /// Push team profile page
    func pushTeamProfile(with teamEntity: ServerMetadataEntity)
}

func ContactServiceInstance() -> ContactServiceProtocol? {
    return ServiceCenter.shared.getServiceInstance(ContactServiceProtocol.self)
}
