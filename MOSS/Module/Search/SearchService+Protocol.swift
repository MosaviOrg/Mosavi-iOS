//
//  SearchService+Protocol.swift
//  MOSS
//

extension SearchService: SearchServiceProtocol {

    func pushSearchAllPage() {
        // Delete the index of expired messages
        Task {
            await ChatServiceInstance()?.purgeExpiredBARMessages()
        }
        let searchVC = SearchAllRootViewController()
        Self.topNav?.pushViewController(searchVC, animated: true)
    }

    func pushSearchChatPage(config: SearchChatPageConfiguration) -> SearchServicePresentResult {
        let searchVC = SearchChatRootViewController(config: config)
        Self.topNav?.pushViewController(searchVC, animated: true)
        return searchVC
    }

    func pushPubkeySearchPage() {
        let contactSearchVC = PubkeySearchViewController()
        Self.topNav?.pushViewController(contactSearchVC, animated: true)
    }

    func pushSearchMessagePage(chatID: String) {
        // Delete the index of expired messages
        Task {
            await ChatServiceInstance()?.purgeExpiredBARMessages()
        }
        Self.pushSearchMessagePage(chatID: chatID, pageFrom: .chatDetail)
    }

    func buildSearchResultView(config: SearchResultViewConfiguration) -> SearchResultView {
        let view = GenericSearchResultView(config: config)
        return view
    }

    func onServiceInit() {

    }
}
