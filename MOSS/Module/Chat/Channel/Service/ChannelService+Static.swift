//
//  ChannelService+Static.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import MossKit
import UIKit

extension SettingsEntityName {
    /// Whether the current user has successfully created at least one channel
    static var hasCreatedChannel = registerName("hasCreatedChannel")
}

extension ChannelService {
    static var topNavigationController: UINavigationController? {
        Responder.topNavigationController
    }

    /// Channel creation entry
    /// Show the guide page on first creation; after one successful creation, go straight to the creation page
    static func presentChannelCreate() {
        let hasCreatedChannel: Bool = SettingsOpr.shared.findByName(name: .hasCreatedChannel) ?? false
        if hasCreatedChannel {
            pushChannelCreatePage()
        } else {
            let vc = ChannelGuideViewController()
            topNavigationController?.pushViewController(vc, animated: true)
        }
    }

    /// Enter the channel creation page
    static func pushChannelCreatePage() {
        let config = ChannelEditInfoViewController.Configuration(enterFrom: .create)
        let vc = ChannelEditInfoViewController(configuration: config)
        topNavigationController?.pushViewController(vc, animated: true)
    }

    /// Show the channel @member list
    static func presentChannelMention(config: ChannelMentionListViewController.Configuration) {
        let mentionVC = ChannelMentionListViewController(config: config)
        let channelNav = ChatBaseNavigationController(rootViewController: mentionVC)
        topNavigationController?.present(channelNav, animated: true)
    }

    /// Show the member selection list for channel owner transfer
    static func presentChannelChangeOwner(channelId: String) {
        if let info = channelService?.dbCoordinator.ownerTransferData[channelId], info.isExpired == false {
            // An existing, unexpired transfer record goes straight to the transfer detail page
            let changeOwnerVC = ChannelChangeOwnerViewController(channelId: channelId)
            topNavigationController?.pushViewController(changeOwnerVC, animated: true)
        } else {
            let selectVC = ChannelOwnerSelectListViewController(channelId: channelId)
            let channelNav = ChatBaseNavigationController(rootViewController: selectVC)
            topNavigationController?.present(channelNav, animated: true)
        }
    }

    /// Enter the channel announcement page
    static func pushChannelNotice(channelId: String) {
        guard let channelEntity = ChannelMetadataOpr.shared.find(id: channelId),
            let selfMemberEntity = ChannelMemberOpr.shared.findSelf(channelId: channelId)
        else {
            return
        }
        let noticeVC = ChannelNoticeViewController(
            channelEntity: channelEntity,
            memberEntity: selfMemberEntity
        )
        topNavigationController?.pushViewController(noticeVC, animated: true)
    }

    /// Enter the channel admin page.
    static func pushChannelAdminList(channelId: String) {
        guard let selfMemberEntity = ChannelMemberOpr.shared.findSelf(channelId: channelId) else {
            return
        }
        guard selfMemberEntity.role == .owner || selfMemberEntity.role == .admin else {
            MSAlert.showSingleAlert(title: "channel_manage_no_longer_admin_action_blocked".localized)
            return
        }

        let adminListVC = ChannelAdminListViewController(channelId: channelId)
        topNavigationController?.pushViewController(adminListVC, animated: true)
    }

    /// Enter the channel info page; owner/admins enter edit mode, regular members enter view mode.
    static func pushChannelInfo(channelId: String) {
        guard let selfMemberEntity = ChannelMemberOpr.shared.findSelf(channelId: channelId) else {
            return
        }

        let enterFrom: ChannelEditInfoViewController.EnterFrom
        if selfMemberEntity.role == .owner || selfMemberEntity.role == .admin {
            enterFrom = .detailEditor
        } else {
            enterFrom = .detailViewer
        }
        let config = ChannelEditInfoViewController.Configuration(
            enterFrom: enterFrom,
            channelId: channelId
        )
        let editInfoVC = ChannelEditInfoViewController(configuration: config)
        topNavigationController?.pushViewController(editInfoVC, animated: true)
    }

    /// Show the channel add-member page; pre-checks such as invisible mode and full capacity are handled internally.
    static func presentChannelAddMember(
        channelId: String,
        membersDidChangeHandler: (() -> Void)? = nil
    ) {
        guard ChannelMemberOpr.shared.findSelf(channelId: channelId)?.isHidden != true else {
            MSAlert.showToast(title: "channel_invisible_restricted_action_toast".localized)
            return
        }
        guard !showMemberLimitReachedToastIfNeeded(channelId: channelId) else {
            return
        }
        let addMemberVC = ChannelAddMemberViewController(channelId: channelId)
        addMemberVC.membersDidChangeHandler = membersDidChangeHandler
        let channelNav = ChatBaseNavigationController(rootViewController: addMemberVC)
        topNavigationController?.present(channelNav, animated: true)
    }

    /// Show the channel remove-member page.
    static func presentChannelRemoveMember(
        channelId: String,
        membersDidChangeHandler: (() -> Void)? = nil
    ) {
        let removeMemberVC = ChannelRemoveMemberViewController(channelId: channelId)
        removeMemberVC.membersDidChangeHandler = membersDidChangeHandler
        let channelNav = ChatBaseNavigationController(rootViewController: removeMemberVC)
        topNavigationController?.present(channelNav, animated: true)
    }

    /// Show a toast when the channel member limit is reached; returning true means the caller should abort entering the add-member page.
    private static func showMemberLimitReachedToastIfNeeded(channelId: String) -> Bool {
        let maxCount = AppSettings.Chat.maxChannelMemberCount
        guard maxCount > 0,
              let metadata = ChannelMetadataOpr.shared.find(id: channelId),
              metadata.memberCount >= maxCount else {
            return false
        }
        MSAlert.showToast(title: "channel_member_count_limit_reached_toast".localized)
        return true
    }

    /// docs: metadata only returns linkCode; the client must compose the full share URL
    static func composeChannelShareLink(linkCode: String) -> String? {
        let safeCode = linkCode.trimmed
        guard !safeCode.isEmpty else {
            return nil
        }

        guard let pickedDomain = AppSettings.Chat.shareLinkDomains.randomElement() else {
            return nil
        }
        let normalizedDomain = pickedDomain.trimmed.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        guard !normalizedDomain.isEmpty else {
            return nil
        }
        return "\(normalizedDomain)/channel/\(safeCode)"
    }
}

// MARK: - Block Navigation

extension ChannelService {
    /// If the navigation stack contains the message page of the given channel, pop back to the root page.
    static func popToRootIfChannelMessagePageExists(channelId: String) {
        DispatchQueue.asyncMain {
            guard let activeChannelMessageVC = Self.activeChannelMessageViewController,
                  activeChannelMessageVC.channelId == channelId,
                  let navigationController = activeChannelMessageVC.navigationController else {
                return
            }
            NSObject.cyl_dismissAll {
                navigationController.popToRootViewController(animated: true)
            }
        }
    }
}
