//
//  GroupChatDBCoordinator+Admin.swift
//  MOSS
//

import MossClientDB

extension GroupChatDBCoordinator {

    /// Only used when incrementally updating the admin list, no member changes involved
    func handleAdminUpdated(
        groupId: String,
        versionNumber: GroupVersionNumber,
        addedAdminList: [String] = [],
        removedAdminList: [String] = []
    ) throws {
        try UserDatabaseHelper.run { [weak self] _ in
            guard let self else { return }
            let metadataVer = groupMetadataOpr.findVer(id: groupId)
            if versionNumber.metadataVer < metadataVer {
                // Version not updated, ignore
                Self.logInfo("Ignore admin update for group \(groupId), current metadataVer: \(metadataVer), incoming metadataVer: \(versionNumber.metadataVer)")
                return
            }
            /* Remove admins */
            try groupMemberOpr.removeAdmin(groupId: groupId, pubkeyList: removedAdminList)
            /* Add admins */
            try groupMemberOpr.addAdmin(groupId: groupId, pubkeyList: addedAdminList)

            // Update the metadata version number
            try groupMetadataOpr.updateVer(id: groupId, ver: versionNumber.metadataVer)
        }
    }

    /// Full update for owner and admins: delete previous admin roles and set the new admin list, including the owner
    /// - Parameters:
    ///  - groupId: group id
    ///  - versionNumber: version number
    ///  - owner: owner pubkey (may be empty); if omitted, the owner is not modified
    ///  - adminList: admin pubkey list (excluding the owner); an empty array means no admins
    func handleRolesReset(
        groupId: String,
        versionNumber: GroupVersionNumber,
        owner: String? = nil,
        adminList: [String]? = nil
    ) throws {
        try UserDatabaseHelper.run { [weak self] _ in
            guard let self else { return }
            let metadataVer = groupMetadataOpr.findVer(id: groupId)
            if versionNumber.metadataVer < metadataVer {
                // Version not updated, ignore
                Self.logInfo("Ignore admin reset for group \(groupId), current metadataVer: \(metadataVer), incoming metadataVer: \(versionNumber.metadataVer)")
                return
            }
            
            // Reset the admin list
            try groupMemberOpr.resetAllRoles(
                groupId: groupId,
                owner: owner,
                adminList: adminList
            )
            
            // Update the metadata version number
            try groupMetadataOpr.updateVer(id: groupId, ver: versionNumber.metadataVer)
        }
    }
}
