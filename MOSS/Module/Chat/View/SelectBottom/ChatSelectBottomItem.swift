//
//  ChatSelectBottomItem.swift
//  MOSS
//

import MossClientDB

protocol ChatSelectBottomItem {
    var bottomChatId: String { get }
    var bottomChatType: ChatType { get }
    var bottomDisplayName: String { get }
    var bottomAvatarURL: URL? { get }
}
