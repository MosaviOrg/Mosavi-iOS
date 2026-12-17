//
//  ChatMessageGroupViewController+Action.swift
//  MOSS
//

import MossClientUI
import MossClientDB

extension ChatMessageGroupViewController {

    func showGroupCallList() {
        ChatILog("Present group call member for group: \(groupId)")
        let groupCallData = ChatCallServiceInstance.currentGroupCallData
        if let groupCallInfo = groupCallData[groupId] {
            let currentPubkey = AccountServiceInstance()?.loginPubkey
            // When this device has actually joined the room, keep using the existing entry to restore the call page, without asking again whether to join.
            let isCurrentUserCalling = groupCallInfo.contains { info in
                info.pubkey == currentPubkey && info.status == .calling
            }
            if isCurrentUserCalling {
                groupCallJoinAction()
                return
            }

            // The group has an ongoing call but this device has not joined; after confirmation, reuse the join flow of the group banner.
            MSAlert.showAlert(
                title: "group_call_join_current_call_desc".localized,
                leftActionTitle: "universal_cancel_button".localized,
                rightActionTitle: "universal_ok_button".localized,
                rightHandler: { [weak self] in
                    MSAlert.dismissAlert()
                    self?.groupCallJoinAction()
                }
            )
            return
        }

        let config = PresentGroupCallMemberConfiguration(groupId: groupId, callingPubkeys: nil, fromVC: navigationController) { [weak self] list in
            guard let self else { return }
            ChatCallServiceInstance.startGroupCall(chatId: groupId, list: list)
        }
        ChatServiceInstance()?.presentGroupCallMember(config: config)
    }

    func showMentionUserList() {
        ChatILog("Present mention user list for group: \(groupId)")
        let config = GroupMentionViewController.Configuration(groupId: groupId) { [weak self] mentionAll, list in
            guard let self else { return }
            ChatILog("Present mention completion: \(mentionAll), \(list)")
            didFinishedMention(mentionAll: mentionAll, memberList: list)
        }
        GroupService.presentGroupMention(config: config)
    }

    func didFinishedMention(mentionAll: Bool, memberList: [GroupMentionViewController.Configuration.Member]) {
        if mentionAll {
            chatBar.addMentionAll()
        } else if memberList.count > 0 {
            let pubkeyList = memberList.compactMap { member in
                return member.pubkey
            }
            let nameList = memberList.compactMap { member in
                return member.name
            }
            chatBar.addMentionMembers(pubkeyList: pubkeyList, nameList: nameList)
        } else {
            chatBar.addMentionMark()
        }
    }
}
