//
//  MessageUtils.swift
//  MOSS
//

import MossClientDB
import Foundation
import UIKit
import MossKit

struct MessageUtils {
    static var cacheDirectoryPath: String {
        let rootCache = FileManager.default.cachesDirectory
        return rootCache + "/" + cacheDirectory
    }
    static let cacheDirectory = "message_caches"

    static let audioDirectory = "audio"
    static func userAudioCachePath(pubkey: String) -> String {
        let cachePath = cacheDirectoryPath
        return cachePath + "/" + pubkey + "/" + audioDirectory
    }

    static let fileDirectory = "file"
    static func userFileCachePath(pubkey: String) -> String {
        let cachePath = cacheDirectoryPath
        return cachePath + "/" + pubkey + "/" + fileDirectory
    }
}

struct GroupDisplayUtils {
    static func chatNavigationTitle(groupId: String, groupEntity: GroupMetadataEntity?) -> String {
        let titleLimit: Int
        switch UIDevice.screenSizeType {
        case .small:
            titleLimit = 10
        case .medium:
            titleLimit = 12
        case .large:
            titleLimit = 32
        }

        let memberCount = GroupMemberOpr.shared.countMembers(for: groupId) ?? 0
        var title = groupId
        if let remark = groupEntity?.remark, remark.count > 0 {
            title = remark
        } else if let name = groupEntity?.name, name.count > 0 {
            title = name
        }

        if title.count > titleLimit {
            title = String(title.prefix(titleLimit)) + "..."
        }
        return "\(title)(\(memberCount))"
    }
}

struct ChannelDisplayUtils {
    static func chatNavigationTitle(channelId: String, channelEntity: ChannelMetadataEntity?) -> String {
        let titleLimit: Int
        switch UIDevice.screenSizeType {
        case .small:
            titleLimit = 10
        case .medium:
            titleLimit = 12
        case .large:
            titleLimit = 32
        }

        let memberCount = ChannelMemberOpr.shared.countMembers(for: channelId) ?? 0
        var title = channelEntity?.channelName ?? channelId

        if title.count > titleLimit {
            title = String(title.prefix(titleLimit)) + "..."
        }
        return "\(title)(\(memberCount))"
    }
}
