//
//  GroupService+Static.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import MossKit

extension GroupService {
    static var topNavigationController: UINavigationController? {
        Responder.topNavigationController
    }

    /// Present group create page
    /// - Parameters:
    ///   - fromPubkey: from user pubkey, maybe nil
    static func presentGroupCreate(fromPubkey: String?) {
        let groupCreateVC = GroupChatCreateViewController(fromPubkey: fromPubkey)
        let groupNav = ChatBaseNavigationController(rootViewController: groupCreateVC)
        topNavigationController?.present(groupNav, animated: true)
    }

    /// Push group apply list page
    static func pushGroupApplyList(groupId: String) {
        let applyListVC = GroupApplyListViewController(groupId: groupId)
        topNavigationController?.pushViewController(applyListVC, animated: true)
    }

    /// Push group admin list page
    static func pushGroupAdminList(groupId: String) {
        // Determine whether I am an admin of this group
        let selfMemberEntity = GroupMemberOpr.shared.findSelf(groupId: groupId)
        if let selfMemberEntity, selfMemberEntity.role  == .admin || selfMemberEntity.role == .owner {
            let adminListVC = GroupAdminListViewController(groupId: groupId)
            topNavigationController?.pushViewController(adminListVC, animated: true)
        } else {
            MSAlert.showSingleAlert(title: "group_manage_no_longer_admin_action_blocked".localized)
        }
    }

    /// Push group notification page
    static func pushGroupNotice(groupId: String) {
        guard let groupEntity = GroupMetadataOpr.shared.find(id: groupId),
              let selfMemberEntity = GroupMemberOpr.shared.findSelf(groupId: groupId) else {
            return
        }
        let noticeVC = GroupNoticeViewController(groupEntity: groupEntity, memberEntity: selfMemberEntity)
        topNavigationController?.pushViewController(noticeVC, animated: true)
    }

    static func presentGroupMention(config: GroupMentionViewController.Configuration) {
        let mentionVC = GroupMentionViewController(config: config)
        let groupNav = ChatBaseNavigationController(rootViewController: mentionVC)
        topNavigationController?.present(groupNav, animated: true)
    }

    static func presentGroupChangeOwner(groupId: String) {
        if let info = groupService?.dbCoordinator.changeOwnerData[groupId], info.isExpired == false {
            // An existing, unexpired transfer record goes directly to the transfer detail page
            let changeOwnerVC = GroupChangeOwnerViewController(groupId: groupId)
            topNavigationController?.pushViewController(changeOwnerVC, animated: true)
        } else {
            let selectVC = GroupOwnerSelectViewController(groupId: groupId)
            let groupNav = ChatBaseNavigationController(rootViewController: selectVC)
            topNavigationController?.present(groupNav, animated: true)
        }
    }
}
