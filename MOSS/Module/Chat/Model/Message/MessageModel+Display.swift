//
//  MessageModel+Display.swift
//  MOSS
//

import Foundation

extension MessageModel {
    static var showMemberNameKey: UInt8 = 0
    /// Whether to show the member name.
    /// True when "Show member names" is enabled for the group/channel; when disabled, the name text is not shown even if there is an identity badge.
    var showMemberName: Bool {
        get {
            return objc_getAssociatedObject(self, &Self.showMemberNameKey) as? Bool ?? false
        }
        set {
            objc_setAssociatedObject(self, &Self.showMemberNameKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
            updateDisplayLayout()
        }
    }

    /// Whether the member info row is needed above the message bubble.
    /// This row may be "member name + badge", or only the "badge" when member names are turned off.
    var showsMemberInfoView: Bool {
        guard ownerType == .other else {
            return false
        }
        return showMemberName || hasMemberRoleBadge
    }

    /// Whether the sender's member identity badge needs to be shown for the current message.
    var hasMemberRoleBadge: Bool {
        if let channelMemberRole = userModel.channelMemberRole, channelMemberRole != .member {
            return true
        }
        if let groupMemberRole = userModel.groupMemberRole, groupMemberRole != .member {
            return true
        }
        return false
    }

    func updateDisplayLayout() {
        if showsMemberInfoView {
            layoutModel.nameHeight = MessageCellBaseUI.Name.height
            layoutModel.nameBottomOffset = MessageCellBaseUI.Name.bottomOffset
        } else {
            layoutModel.nameHeight = 0.0
            layoutModel.nameBottomOffset = 0.0
        }
    }
}
