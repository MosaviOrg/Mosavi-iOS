//
//  ChatDetailCellDelegate.swift
//  MOSS
//

import MossClientDB
import Foundation

protocol ChatDetailCellProtocol {
    var delegate: ChatDetailCellDelegate? { get set }
    var cellType: ChatDetailCellType? { get set }

    func hideSeparatorLine(isHidden: Bool)

    func updateChat(chatEntity: ChatEntity?)

    func updateUser(userEntity: UserMetadataEntity?)

    func updateGroup(groupEntity: GroupMetadataEntity?)

    func updateChannel(channelEntity: ChannelMetadataEntity?)

    func updateSelfMember(memberEntity: GroupMemberEntity?)

    func updateSelfChannelMember(memberEntity: ChannelMemberEntity?)
}

extension ChatDetailCellProtocol {
    func hideSeparatorLine(isHidden: Bool) {}
    func updateChat(chatEntity: ChatEntity?) {}
    func updateUser(userEntity: UserMetadataEntity?) {}
    func updateGroup(groupEntity: GroupMetadataEntity?) {}
    func updateChannel(channelEntity: ChannelMetadataEntity?) {}
    func updateSelfMember(memberEntity: GroupMemberEntity?) {}
    func updateSelfChannelMember(memberEntity: ChannelMemberEntity?) {}
}

protocol ChatDetailCellDelegate: AnyObject {
    // Common interactions (DM / Group / Channel)
    func didTapMember(pubkey: String)
    func didTapAddMember()
    func didTapRemoveMember()
    func didChangeMute(enabled: Bool)
    func didChangeSticky(enabled: Bool)
    func didChangeSaveToContacts(enabled: Bool)
    func didChangeOnScreenNames(enabled: Bool)
    func didChangeChannelPublicSearch(enabled: Bool)
    func didChangeChannelAllMute(enabled: Bool)
    // Currently used only by DM / Group
    func burnAfterReadTTLAction(enable: Bool)

    // Group only
    func groupMemberCellShareAction()
    func groupAllowShareAction(enable: Bool)
    func groupRequiresReviewAction(enable: Bool)
}

extension ChatDetailCellDelegate {
    func didTapMember(pubkey: String) {}
    func didTapAddMember() {}
    func didTapRemoveMember() {}
    func didChangeMute(enabled: Bool) {}
    func didChangeSticky(enabled: Bool) {}
    func didChangeSaveToContacts(enabled: Bool) {}
    func didChangeOnScreenNames(enabled: Bool) {}
    func didChangeChannelPublicSearch(enabled: Bool) {}
    func didChangeChannelAllMute(enabled: Bool) {}
    func burnAfterReadTTLAction(enable: Bool) {}

    func groupMemberCellShareAction() {}
    func groupAllowShareAction(enable: Bool) {}
    func groupRequiresReviewAction(enable: Bool) {}
}
