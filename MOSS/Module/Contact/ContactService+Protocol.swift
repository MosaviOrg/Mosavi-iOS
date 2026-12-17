//
//  ContactService+Protocol.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import MossClientRelay

extension ContactService: ContactServiceProtocol {

    var newFriendBadgeCount: Int {
        get { _newFriendBadgeCount }
        set { _newFriendBadgeCount = newValue }
    }

    func pushContactAdd() {
        let contactAddVC = ContactAddViewController()
        topNavigationController?.pushViewController(contactAddVC, animated: true)
    }

    func pushNewFriends() {
        let newFriendsVC = NewFriendsViewController()
        newFriendsVC.deinitBlock = { [weak self] in
            guard let self else { return }
            clearNewFriendBadge()
        }
        topNavigationController?.pushViewController(newFriendsVC, animated: true)
        clearNewFriendBadge()
    }

    func checkAndPushSendRequest(with pubkey: String) {
        let relationship = ContactRelationshipOpr.shared.getRelationship(with: pubkey)
        // If I deleted them but they did not delete me, there is no need to open the request page
        if relationship.contains(.deletedFromMe), relationship.contains(.inOthersContact) {
            sendContactApply(pubkey: pubkey) { success in
                if !success {
                    MSAlert.showNetworkErrorToast()
                }
            }
            return
        }

        let sendRequestVC = ContactSendRequestViewController(pubkey: pubkey)
        topNavigationController?.pushViewController(sendRequestVC, animated: true)
    }

    func checkAndSendRequest(with pubkey: String) {
        let relationship = ContactRelationshipOpr.shared.getRelationship(with: pubkey)
        // They deleted me; send a request directly without opening the request page
        if relationship.contains(.deletedFromOther) {
            sendContactApply(pubkey: pubkey) { success in
                if success {
                    MSAlert.showSingleAlert(title: "universal_sent_toast".localized)
                } else {
                    MSAlert.showNetworkErrorToast()
                }
            }
            return
        }
        // Already in my contact, no need to send request
        if relationship.contains(.inMyContact) {
            MSAlert.showToast(title: "chat_single_content_block_add_friend_popup".localized)
        }
    }

    func presentContactList(config: PresentContactListConfiguration) -> ContactServicePresentResult {
        switch config.enterFrom {
        case .contactCard, .groupShare:
            let contactList = ChatContactCardViewController(config: config)
            let nav = ChatBaseNavigationController(rootViewController: contactList)
            topNavigationController?.present(nav, animated: true)
            return contactList
        case .forward:
            let contactList = ForwardContactListViewController(config: config)
            topNavigationController?.pushViewController(contactList, animated: true)
            return contactList
        }
    }

    func presentGroupList(config: PresentGroupListConfiguration) -> ContactServicePresentResult {
        let groupList = GroupChatListViewController(config: config)
        topNavigationController?.pushViewController(groupList, animated: true)
        return groupList
    }

    func presentChannelList(config: PresentChannelListConfiguration) -> ContactServicePresentResult {
        let channelList = ChannelChatListViewController(config: config)
        topNavigationController?.pushViewController(channelList, animated: true)
        return channelList
    }

    // MARK: Profile

    func pushContactProfile(with pubkeyHex: String) {
        let config = PushContactProfileConfiguration(pubkeyHex: pubkeyHex)
        pushContactProfile(with: config)
    }

    func pushContactProfile(with configuration: PushContactProfileConfiguration) {
        let pubkeyHex = configuration.pubkeyHex
        if let entity = UserMetadataOpr.shared.find(pubkey: pubkeyHex) {
            pushProfile(userEntity: entity, navigation: configuration.navigation) {
                configuration.completion?(true)
            }
            // Update user new entity
            metadataFetchQueue.add(pubkey: pubkeyHex)
        } else {
            searchAndPushProfile(pubkey: pubkeyHex, navigation: configuration.navigation, completion: configuration.completion)
        }
    }

    func pushContactProfile(with userEntity: UserMetadataEntity) {
        pushProfile(userEntity: userEntity) {}
    }

    func pushTeamProfile(with teamEntity: ServerMetadataEntity) {
        let teamProfileVC = TeamProfileViewController(teamEntity: teamEntity)
        topNavigationController?.pushViewController(teamProfileVC, animated: true)
    }

    func onServiceInit() {}
}
