//
//  ChatMemberSearchView+Define.swift
//  MOSS
//

import Foundation
import MossKit

enum ChatMemberSearchState {
    case disable
    case disabledUnselected
    case unselect
    case select

    var toMultiSelectState: SearchBaseModel.MultiSelectState {
        switch self {
        case .disable:
            return .disable
        case .disabledUnselected:
            return .disabledUnselected
        case .unselect:
            return .unselect
        case .select:
            return .select
        }
    }
}

protocol ChatMemberSearchViewDelegate: AnyObject {
    func getSearchModelState(pubkey: String) -> ChatMemberSearchState
    func searchDidCanceled()
    func shouldSelectSearchModel(pubkey: String) -> Bool
    func searchDidSelected(model: SearchUserModel)

    /// Optional
    func searchDidUnselected(pubkey: String)
}

extension ChatMemberSearchViewDelegate {
    func shouldSelectSearchModel(pubkey: String) -> Bool {
        return true
    }

    func searchDidUnselected(pubkey: String) {}
}

extension ChatMemberSearchView {

    /// Simple rate gate: only decides whether this call may proceed; it does not schedule or delay execution.
    /// Rejected calls must still be wrapped up by the caller, e.g. ending the MJRefresh footer loading state.
    final class RateLimitGate {
        private let interval: TimeInterval
        private var lastPassedDate: Date?

        init(interval: TimeInterval) {
            self.interval = interval
        }

        /// Returns true if this call passes and records the pass time; returns false if still within the cooldown window.
        func tryPass(now: Date = Date()) -> Bool {
            if let lastPassedDate,
               now.timeIntervalSince(lastPassedDate) < interval {
                return false
            }
            lastPassedDate = now
            return true
        }

        func reset() {
            lastPassedDate = nil
        }
    }

    enum Mode {
        /// Search the contact list. Creating a group, adding group members and adding channel members share the same logic inside SearchView;
        /// the disable rules are controlled by the outer delegate / contact list view.
        case contact
        /// Group member removal search.
        case groupRemove
        /// Group member list search, read-only.
        case groupMemberList
        /// Group call invitee search.
        case groupCall
        /// Group admin selection search.
        case groupAdmin
        /// Channel member list "All" search; mode is not passed, so the server handles invisible-member visibility based on the caller's identity.
        case channelMemberList
        /// Channel member search that filters out invisible members; used for read-only scenarios such as @ mentions and channel owner transfer where invisible members cannot be selected.
        case channelNonHidden
        /// Channel blocklist search, read-only.
        case channelBlockList
        /// Channel member search, used to pick users to block.
        case channelBlockAdd
        /// Channel blocklist search, used to pick users to remove from the blocklist.
        case channelBlockRemove
        /// Channel member removal search.
        case channelRemove
        /// Channel admin selection search; filters out invisible members but keeps the selectable style and the outer disable rules.
        case channelAdmin
    }

    struct Configuration {
        let mode: Mode
        let chatId: String?
    }
}
