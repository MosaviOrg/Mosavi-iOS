//
//  MossApiCode.swift
//  MOSS
//

/// Server business response codes.
/// Note: this enum is a code mapping model, not an `Error` type.
/// Convert from `ApiServiceError.code` when handling failures.
enum MossApiCode: Int, Codable, CustomStringConvertible {
    /// Success
    case success = 0
    /// No group data
    case noGroupsFound = 4702
    /// Daily feedback submissions are limited (currently 5 per day)
    case feedbackLimit = 4803
    /// Invalid request parameters
    case requestParamsError = 6400
    /// App version too old
    case appVersionTooOldError = 6405
    /// Internal server error
    case internalServerError = 6501
    /// Group not found
    case groupNotFound = 6601
    /// Group already exists
    case groupAlreadyExists = 6602
    /// Group member not found
    case groupMemberNotFound = 6603
    /// Insufficient group permissions
    case groupPermissionDenied = 6604
    /// Not the group owner
    case notGroupOwner = 6606
    /// Join group request not found
    case joinRequestNotFound = 6607
    /// QR code expired
    case joinGroupInvalidQRCode = 6610
    /// Group member limit reached
    case groupMemberLimitExceeded = 6611
    /// Group disbanded
    case groupAlreadyDisbanded = 6612
    /// Group admin limit reached
    case groupAdminLimitExceeded = 6614
    /// User exceeded the limit of joined groups
    case userGroupLimitExceeded = 6615
    /// User exceeded the limit of owned groups
    case userOwnedGroupLimitExceeded = 6616
    /// User exceeded the limit of managed groups
    case userAdminGroupLimitExceeded = 6617
    /// Group name too long
    case groupNameTooLong = 6618
    /// Group announcement too long
    case groupNoticeTooLong = 6619
    /// Member nickname too long
    case groupMemberAliasTooLong = 6620
    /// Group version mismatch
    case groupVersionMismatch = 6621
    /// Group batch operation limit exceeded
    case groupBatchSizeLimitExceeded = 6625
    /// Group member count mismatch
    case groupMemberCountMismatch = 6626
    /// An owner transfer already exists; duplicate owner transfer request
    case groupOwnerChangeDuplicateApply = 6628
    /// Owner transfer request expired
    case ownerTransferInvalidated = 6629
    /// Channel owner transfer request expired
    case channelOwnerTransferInvalidated = 7608
    /// On a 1v1 simultaneous dial, this outgoing call lost; the client should wait for the peer's incoming call to take over
    case callGlareLost = 8613
    /// The DM peer's version does not support the new call
    case calleeVersionIncompatible = 8615
    /// None of the selected group members' versions support the new call
    case inviteesVersionIncompatible = 8616

    var description: String {
        switch self {
        case .success:
            return "Success. code: \(rawValue)"
        case .noGroupsFound:
            return "No groups found. code: \(rawValue)"
        case .feedbackLimit:
            return "You have reached the daily feedback limit. code: \(rawValue)"
        case .appVersionTooOldError:
            return "\("group_error_app_version_too_low_toast".localized) \(rawValue)"
        case .requestParamsError, .internalServerError:
            return "\("universal_fallback_action_failed_with_error_code_tip".localized) \(rawValue)"
        case .groupNotFound:
            return "\("group_error_group_not_found_toast".localized) \(rawValue)"
        case .groupAlreadyExists:
            return "\("group_error_group_already_exists_toast".localized) \(rawValue)"
        case .groupMemberNotFound:
            return "\("group_member_not_in_group_or_channel_toast".localized) \(rawValue)"
        case .groupPermissionDenied:
            return "\("group_error_no_permission_toast".localized) \(rawValue)"
        case .notGroupOwner:
            return "\("group_error_owner_permission_required_toast".localized) \(rawValue)"
        case .joinRequestNotFound:
            return "\("group_error_join_request_not_found_toast".localized) \(rawValue)"
        case .joinGroupInvalidQRCode:
            return "\("group_error_join_request_expired_toast".localized) \(rawValue)"
        case .groupMemberLimitExceeded:
            return "\("group_error_member_limit_reached_toast".localized) \(rawValue)"
        case .groupAlreadyDisbanded:
            return "\("group_error_group_disbanded_toast".localized) \(rawValue)"
        case .groupAdminLimitExceeded:
            return "\("group_error_admin_limit_reached_toast".localized) \(rawValue)"
        case .userGroupLimitExceeded:
            return "\("group_error_joined_group_limit_reached_toast".localized) \(rawValue)"
        case .userOwnedGroupLimitExceeded:
            return "\("group_error_owned_group_limit_reached_toast".localized) \(rawValue)"
        case .userAdminGroupLimitExceeded:
            return "\("group_error_admin_role_limit_reached_toast".localized) \(rawValue)"
        case .groupNameTooLong:
            return "\("group_error_group_name_too_long_toast".localized) \(rawValue)"
        case .groupNoticeTooLong:
            return "\("group_error_announcement_too_long_toast".localized) \(rawValue)"
        case .groupMemberAliasTooLong:
            return "\("group_error_member_group_nickname_too_long_toast".localized) \(rawValue)"
        case .groupVersionMismatch:
            return "\("group_error_version_mismatch_data_toast".localized) \(rawValue)"
        case .groupBatchSizeLimitExceeded:
            return "\("group_error_batch_operation_limit_exceeded_toast".localized) \(rawValue)"
        case .groupMemberCountMismatch:
            return "\("group_error_group_member_count_mismatch_toast".localized) \(rawValue)"
        case .groupOwnerChangeDuplicateApply:
            return "\("group_transfer_ownership_invitation_duplicate_request_toast".localized) \(rawValue)"
        case .ownerTransferInvalidated:
            return "\("group_transfer_invite_unavailable_toast".localized) \(rawValue)"
        case .channelOwnerTransferInvalidated:
            return "\("channel_transfer_recipient_invitation_no_longer_valid_toast".localized) \(rawValue)"
        case .callGlareLost:
            return "CALL_GLARE_LOST. code: \(rawValue)"
        case .calleeVersionIncompatible:
            return "\("call_version_incompatible_dialog_title".localized) \(rawValue)"
        case .inviteesVersionIncompatible:
            return "\("call_group_all_incompatible_dialog_title".localized) \(rawValue)"
        }
    }
}
