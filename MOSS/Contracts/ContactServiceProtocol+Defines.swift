//
//  ContactServiceProtocol+Defines.swift
//  MOSS
//

extension Notification.Name {

    /// Contact new friends count did update
    /// - UserInfo key: new_friends_count
    static var newFriendsDidUpdated = Notification.Name("newFriendsDidUpdated")
}

/// - 1st string -> pubkey hex
/// - 2rd string -> extra message
typealias ChatContactListConfirmBlock = ((String, String?) -> Void)
public enum ContactListEnterFrom {
    /// share contact card from dm/group msg page
    case contactCard
    /// share group card from group detail page
    case groupShare
    /// multselect contact from chat forward
    case forward
}

struct PresentContactListConfiguration {
    let enterFrom: ContactListEnterFrom
    var chatId: String?
    var prepareContactSelect: ((String) -> Bool)?
    var checkContactSelect: ((String) -> Bool)?
    var completeContactSelect: ((String) -> Void)?
    var confirmBlock: ChatContactListConfirmBlock?
}

public enum GroupListEnterFrom {
    case contactTab
    case forward
}

struct PresentGroupListConfiguration {
    let enterFrom: GroupListEnterFrom
    var prepareGroupSelect: ((String) -> Bool)?
    var checkGroupSelect: ((String) -> Bool)?
    var completeGroupSelect: ((String) -> Void)?
}

public enum ChannelListEnterFrom {
    case contactTab
    case forward
}

struct PresentChannelListConfiguration {
    let enterFrom: ChannelListEnterFrom
    var prepareChannelSelect: ((String) -> Bool)?
    var checkChannelSelect: ((String) -> Bool)?
    var completeChannelSelect: ((String) -> Void)?
}

struct PushContactProfileConfiguration {
    let pubkeyHex: String
    var navigation: UINavigationController?
    var completion: ((Bool) -> Void)?
}

protocol ContactServicePresentResult: AnyObject {
    func refreshContact()
}
