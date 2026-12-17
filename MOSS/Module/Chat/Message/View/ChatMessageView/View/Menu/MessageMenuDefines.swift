//
//  MessageMenuDefines.swift
//  MOSS
//

import Foundation

enum MessageMenuType {
    case copy
    case selectAll
    case forward
    case recall
    case delete
    case quote
    case block
    case speaker
    case earpiece
    case silentPlay

    var typeTitle: String {
        switch self {
        case .copy:
            return "chat_message_menu_copy".localized
        case .selectAll:
            return "chat_message_menu_select_all".localized
        case .forward:
            return "chat_message_menu_forward".localized
        case .recall:
            return "chat_message_menu_recall".localized
        case .delete:
            return "chat_message_menu_delete".localized
        case .quote:
            return "chat_message_menu_quote".localized
        case .block:
            return "channel_profile_manage_ban_menu".localized
        case .speaker:
            return "chat_message_menu_speaker_on".localized
        case .earpiece:
            return "chat_message_menu_speaker_off".localized
        case .silentPlay:
            return "chat_message_menu_silent_play".localized
        }
    }

    var typeImage: UIImage {
        switch self {
        case .copy:
            return .messageMenuCopy
        case .selectAll:
            return .messageMenuSelectall
        case .forward:
            return .messageMenuForward
        case .recall:
            return .messageMenuRecall
        case .delete:
            return .messageMenuDelete
        case .quote:
            return .messageMenuQuote
        case .block:
            return .channelBlockIcon
        case .speaker:
            return .messageMenuSpeaker
        case .earpiece:
            return .messageMenuEarpiece
        case .silentPlay:
            return .messageMenuSilentPlay
        }
    }
}

struct MessageMenuBaseUI {
    static let collectionPadding = 8.0
    static let itemWidth = 52.0
    static let itemMinHeight = (40.0 + 8.0*2)
    static let itemMaxHeight = (56.0 + 8.0*2)
    static let itemPadding = 4.0

    static let menuFont = UIFont.pingFangRegular(ofSize: .bodySmall)
}
