//
//  ChatTabTableViewDelegate.swift
//  MOSS
//

import Foundation

protocol ChatTabTableViewDelegate: AnyObject {
    func didSelectedSearch()

    func didSelectedSticky(isSticky: Bool)

    func didSelectedChat(chat: ChatModel)

    func didSelectedRead(chat: ChatModel)

    func didSelectedHide(chat: ChatModel)

    func didSelectedDelete(chat: ChatModel)
}
