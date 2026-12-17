//
//  SearchRootBaseViewController+Action.swift
//  MOSS
//

extension SearchRootBaseViewController {
    func enterSearchMore(cellType: SearchResultCellType) {
        let searchMoreType: SearchMoreViewController.SearchMoreType?
        var initModels: [SearchBaseModel] = []
        switch cellType {
        case .contactMore:
            searchMoreType = .contact
            initModels = resultView.contactModels
        case .groupMore:
            searchMoreType = .group
            initModels = resultView.groupModels
        case .channelJoinedMore:
            searchMoreType = .channelJoined
            initModels = resultView.channelModels
        case .channelUnjoinedMore:
            searchMoreType = .channelUnjoined
            initModels = resultView.unjoinedChannelModels
        case .chatMore:
            searchMoreType = .chat
            initModels = resultView.chatMsgModels
        default:
            searchMoreType = nil
        }
        guard let type = searchMoreType else {
            return
        }
        let config = SearchMoreViewController.Configuration(
            searchType: type,
            enterFrom: moreEnterFrom,
            initSearchText: searchText,
            initModels: initModels
        )
        let moreVC = SearchMoreViewController(config: config)
        moreVC.delegate = self
        navigationController?.pushViewController(moreVC, animated: true)
        searchMoreVC = moreVC
    }

    private var moreEnterFrom: SearchMoreViewController.EnterFrom {
        switch resultViewType {
        case .normal:
            return .search
        case .multiSelect:
            return .forward
        }
    }
}
