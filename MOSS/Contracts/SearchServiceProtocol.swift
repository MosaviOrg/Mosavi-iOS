//
//  SearchServiceProtocol.swift
//  MOSS
//

import Foundation
import MossKit

struct SearchChatPageConfiguration {
    var prepareChatSelect: ((String) -> Bool)?
    var checkChatSelect: ((String) -> Bool)?
    var completeChatSelect: ((String) -> Void)?
}

protocol SearchServicePresentResult: AnyObject {
    func updateSearch()
}

struct SearchResultViewConfiguration {
    enum SearchType {
        case contact
        case block
        case contactGroup
        case forwardGroup
        case contactChannel
        case forwardChannel
    }

    enum ViewType {
        case normal
        case multiSelect
    }

    let searchType: SearchType
    let viewType: ViewType
    var cancelSearchBlock: (() -> Void)?
    var prepareUserSelect: ((String) -> Bool)?
    var checkContactSelect: ((String) -> Bool)?
    var completeContactSelect: ((String) -> Void)?
}

protocol SearchResultViewProtocol {
    init(config: SearchResultViewConfiguration)
    func search(text: String?)
}
typealias SearchResultView = UIView & SearchResultViewProtocol

protocol SearchServiceProtocol: MSServiceProtocol {

    /// Push global search root page (contacts, groups, channels, chat messages)
    func pushSearchAllPage()

    /// Push chat-target search page for selection flows (contact/group/channel)
    @discardableResult
    func pushSearchChatPage(config: SearchChatPageConfiguration) -> SearchServicePresentResult

    /// Push pubkey search page (e.g. add friend)
    func pushPubkeySearchPage()

    /// Push message search page within a specified chat
    /// - Parameter chatID: chat identifier
    func pushSearchMessagePage(chatID: String)

    /// Build a reusable search result view for other modules
    func buildSearchResultView(config: SearchResultViewConfiguration) -> SearchResultView
}

func SearchServiceInstance() -> SearchServiceProtocol? {
    return ServiceCenter.shared.getServiceInstance(SearchServiceProtocol.self)
}
