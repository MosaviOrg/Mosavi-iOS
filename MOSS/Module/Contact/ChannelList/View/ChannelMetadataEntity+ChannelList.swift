//
//  ChannelMetadataEntity+ChannelList.swift
//  MOSS
//

import MossClientDB

extension ChannelMetadataEntity {
    enum MultiSelectDisableReason {
        /// The current user is in stealth mode in the channel and forwarding would expose their identity, so selection is disabled.
        case currentUserAnonymousInChannel
        /// The channel has muted all members, so this conversation cannot be a forward target.
        case channelAllMuted
    }

    var multiSelectDisableReason: MultiSelectDisableReason? {
        if isAllMutedForSelf {
            return .channelAllMuted
        }
        if ChannelMemberOpr.shared.findSelf(channelId: id)?.isHidden == true {
            return .currentUserAnonymousInChannel
        }
        return nil
    }

    enum MultiSelectState {
        case disable
        case unselect
        case select
    }

    private static var multiSelectStateKey: UInt8 = 0
    var multiSelectState: MultiSelectState {
        get {
            objc_getAssociatedObject(self, &Self.multiSelectStateKey) as? MultiSelectState ?? .unselect
        }
        set {
            objc_setAssociatedObject(self, &Self.multiSelectStateKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }

    func reverseMultiSelectState() {
        switch multiSelectState {
        case .disable:
            break
        case .unselect:
            multiSelectState = .select
        case .select:
            multiSelectState = .unselect
        }
    }
}
