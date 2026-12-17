//
//  ChatForwardSendCellType.swift
//  MOSS
//

import MossClientUI

protocol ChatForwardSendCellProtocol {
    static func cellHeight(sharedData: ForwardSharedData?) -> CGFloat
    func bind(chatModel: ForwardChatModel?)
    func bind(sharedData: ForwardSharedData?)
    func showSeparatorLine(_ show: Bool)
}
extension ChatForwardSendCellProtocol {
    static func cellHeight(sharedData: ForwardSharedData?) -> CGFloat {
        return 0.0
    }
    func bind(chatModel: ForwardChatModel?) {}
    func bind(sharedData: ForwardSharedData?) {}
    func showSeparatorLine(_ show: Bool) {}
}

enum ChatForwardSendCellType: CaseIterable {
    case chat
    case multiItems
    case text
    case image
    case video
    case file
    case url
    case contact
    case groupShare
    case channelShare

    var cellClass: BaseTableViewCell.Type {
        switch self {
        case .chat:
            return ChatForwardSendChatCell.self
        case .multiItems:
            return ForwardSendMultiItemsCell.self
        case .text:
            return ForwardSendTextCell.self
        case .image:
            return ForwardSendImageCell.self
        case .video:
            return ForwardSendVideoCell.self
        case .file:
            return ForwardSendFileCell.self
        case .url:
            return ForwardSendLinkCell.self
        case .contact:
            return ForwardSendContactCell.self
        case .groupShare:
            return ForwardSendGroupShareCell.self
        case .channelShare:
            return ForwardSendContactCell.self
        }
    }

    var cellIdentifier: String {
        return cellClass.cellIdentifier
    }

    func cellHeight(sharedData: ForwardSharedData?) -> CGFloat {
        switch self {
        case .chat:
            return ChatForwardSendChatCell.cellHeight
        case .multiItems:
            return ForwardSendMultiItemsCell.cellHeight
        case .text:
            return ForwardSendTextCell.cellHeight(sharedData: sharedData)
        case .image:
            return ForwardSendImageCell.cellHeight
        case .video:
            return ForwardSendVideoCell.cellHeight
        case .file:
            return ForwardSendFileCell.cellHeight
        case .url:
            return ForwardSendLinkCell.cellHeight
        case .contact:
            return ForwardSendContactCell.cellHeight
        case .groupShare:
            return ForwardSendGroupShareCell.cellHeight
        case .channelShare:
            return ForwardSendContactCell.cellHeight
        }
    }
}
