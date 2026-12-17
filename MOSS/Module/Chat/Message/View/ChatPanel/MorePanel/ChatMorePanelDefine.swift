//
//  ChatMorePanelDefine.swift
//  MOSS
//

import Foundation

enum ChatMorePanelActionType {
    case album
    case camera
    case contactCard
    case voiceCall
    case videoCall
    case file
    case groupCall

    var itemTitle: String {
        switch self {
        case .album:
            return "chat_panel_album".localized
        case .camera:
            return "chat_panel_camera".localized
        case .contactCard:
            return "chat_panel_contact".localized
        case .voiceCall:
            return "chat_panel_voice".localized
        case .videoCall:
            return "chat_panel_video".localized
        case .file:
            return "chat_panel_file".localized
        case .groupCall:
            return "chat_panel_group_call".localized
        }
    }

    var image: UIImage {
        switch self {
        case .album:
            return .chatPanelAlbum
        case .camera:
            return .chatPanelCamera
        case .contactCard:
            return .chatPanelContact
        case .voiceCall:
            return .chatPanelVoice
        case .videoCall:
            return .chatPanelVideo
        case .file:
            return .chatPanelFile
        case .groupCall:
            return .chatPanelGroupCall
        }
    }
}
