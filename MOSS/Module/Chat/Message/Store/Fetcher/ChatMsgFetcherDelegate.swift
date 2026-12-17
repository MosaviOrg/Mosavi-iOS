//
//  ChatMsgFetcherDelegate.swift
//  MOSS
//

import MossClientDB

protocol ChatMsgFetcherDelegate: AnyObject {

    /// Invoke after use initData function
    func didInitMessages(entities: [MessageEntity])

    /// Invoke after use loadMore function(load history msg)
    func didLoadMoreMessages(entities: [MessageEntity])

    /// Invoke after use pullMore function(load newest msg)
    func didPullMoreMessages(entities: [MessageEntity])

    func didReceiveNewMessages(entities: [MessageEntity])

    /// Invoke after fetched all history messages
    func didUpdateReadEnd()
}
