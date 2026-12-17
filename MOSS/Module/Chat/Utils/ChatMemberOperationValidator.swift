//
//  ChatMemberOperationValidator.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import Foundation
import MossKit

/// Validation for Chat member operations.
enum ChatMemberOperationValidator {
    /// Validates the count of a single batch member operation; shows a unified prompt when the configured limit is exceeded.
    static func validateBatchMemberCount(_ count: Int) -> Bool {
        let maxCount = AppSettings.Chat.batchMemberMaxCount
        guard maxCount > 0, count > maxCount else {
            return true
        }
        let title = String(
            format: "universal_batch_member_count_limit_popup_content".localized,
            String(maxCount)
        )
        MSAlert.showSingleAlert(title: title)
        return false
    }

    /// Validates the group member limit (adding members to an existing group).
    static func validateGroupMemberCount(
        groupId: String,
        selectedCount: Int
    ) -> Bool {
        guard let memberCount = GroupMemberOpr.shared.countMembers(for: groupId) else {
            return true
        }
        return validateGroupMemberCount(
            currentMemberCount: memberCount,
            selectedCount: selectedCount
        )
    }

    /// Validates the group member limit (scenarios without a groupId yet, such as creating a group).
    static func validateGroupMemberCount(
        currentMemberCount: Int,
        selectedCount: Int
    ) -> Bool {
        let maxCount = AppSettings.Chat.maxGroupMemberCount
        guard currentMemberCount + selectedCount > maxCount else {
            return true
        }
        let leftCount = max(0, maxCount - currentMemberCount)
        let title = String(
            format: "group_join_request_check_member_limit_remaining_popup_content".localized,
            String(maxCount),
            String(leftCount)
        )
        MSAlert.showSingleAlert(title: title)
        return false
    }

    /// Validates the channel member limit.
    static func validateChannelMemberCount(
        channelId: String,
        selectedCount: Int
    ) -> Bool {
        let maxCount = AppSettings.Chat.maxChannelMemberCount
        guard maxCount > 0,
              let channelEntity = ChannelMetadataOpr.shared.find(id: channelId),
              channelEntity.memberCount + selectedCount > maxCount else {
            return true
        }
        let leftCount = max(0, maxCount - channelEntity.memberCount)
        let title = String(
            format: "channel_invite_check_member_limit_remaining_popup_content".localized,
            String(maxCount),
            String(leftCount)
        )
        MSAlert.showSingleAlert(title: title)
        return false
    }

    /// Validates the group admin limit.
    static func validateGroupAdminCount(
        currentAdminCount: Int,
        selectedCount: Int
    ) -> Bool {
        let maxCount = AppSettings.Chat.groupAdminMaxCount
        guard currentAdminCount + selectedCount <= maxCount else {
            let title = String(
                format: "group_manage_admin_count_limit_exceeded_toast".localized,
                String(maxCount)
            )
            MSAlert.showSingleAlert(
                title: title,
                actionTitle: "universal_ok_button".localized
            )
            return false
        }
        return true
    }

    /// Validates the channel admin limit.
    static func validateChannelAdminCount(
        currentAdminCount: Int,
        selectedCount: Int
    ) -> Bool {
        let maxCount = AppSettings.Chat.channelAdminMaxCount
        guard currentAdminCount + selectedCount <= maxCount else {
            let title = String(
                format: "channel_profile_manage_admin_count_limit_exceeded_toast".localized,
                String(maxCount)
            )
            MSAlert.showSingleAlert(
                title: title,
                actionTitle: "universal_ok_button".localized
            )
            return false
        }
        return true
    }
}
