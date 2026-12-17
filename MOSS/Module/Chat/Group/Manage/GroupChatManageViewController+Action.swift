//
//  GroupChatManageViewController+Action.swift
//  MOSS
//

import MossClientUI
import MossKit

extension GroupChatManageViewController {
    func changeGroupRequiresReview(enable: Bool) {
        // change group requireReview
        let loadingView = MSAlert.loadingToast(from: self)
        loadingView.presentAlert()
        let groupId = groupEntity.id
        ChatILog("changeGroupRequiresReview group id: \(groupId), enable: \(enable)")
        Task { @MainActor in
            do {
                _ = try await groupService?.updateMetadataInfoV2(id: groupId, requestReview: enable)
                loadingView.dismissAlert()
            } catch {
                ChatELog("changeGroupRequiresReview group id: \(groupId), error: \(error)")
                loadingView.dismissAlert()
                tableView.reloadData()
                error.showApiErrorToast()
            }
        }
    }

    func enterGroupJoinRequestPage() {
        ChatILog("enterGroupJoinRequestPage group id: \(groupEntity.id)")
        GroupService.pushGroupApplyList(groupId: groupEntity.id)
    }

    func presentChangeOwnerPage() {
        ChatILog("presentChangeOwnerPage group id: \(groupEntity.id)")
        GroupService.presentGroupChangeOwner(groupId: groupEntity.id)
    }

    func enterGroupAdminListPage() {
        ChatILog("enterGroupAdminListPage group id: \(groupEntity.id)")
        GroupService.pushGroupAdminList(groupId: groupEntity.id)
    }

    func showGroupDisbandSheet() {
        var config: MSSheetConfiguration = .default()
        config.messageText = "group_manage_disband_popup_desc".localized
        config.redButtonText = "group_manage_disband_popup_btn".localized
        config.redButtonAction = { [weak self] in
            self?.groupDisbandAction()
        }
        MSSheet.showSheet(config: config)
    }

    func groupDisbandAction() {
        let loadingView = MSAlert.loadingToast(from: self)
        loadingView.presentAlert()

        Task {
            do {
                // disband group by api
                try await groupService?.disbandGroup(groupId: groupEntity.id)
                DispatchQueue.asyncMain {
                    loadingView.dismissAlert()
                    self.navigationController?.popToRootViewController(animated: true)
                }
            } catch {
                ChatELog("disbandedGroup error: \(error)")
                DispatchQueue.asyncMain {
                    loadingView.dismissAlert()
                    error.showApiErrorToast()
                }
            }
        }
    }
}
