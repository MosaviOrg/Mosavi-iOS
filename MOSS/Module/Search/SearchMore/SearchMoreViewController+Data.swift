//
//  SearchMoreViewController+Data.swift
//  MOSS
//

import MossKit
import MJRefresh

extension SearchMoreViewController {
    func reloadData() {
        buildCellData()
        tableView.reloadData()
    }

    func prepareHandleData<T>(models: [T]) -> [T] where T: SearchBaseModel {
        models.forEach { model in
            if model.isDisabled {
                model.multiSelectState = .disable
            } else if delegate?.searchMore(self, isModelSelected: model) == true {
                model.multiSelectState = .select
            } else {
                model.multiSelectState = .unselect
            }
        }
        return models
    }

    /// Only chat history and remote unjoined channels support paged loading.
    public func enableLoadMore(enable: Bool) {
        guard config.searchType == .chat || config.searchType == .channelUnjoined else {
            tableView.mj_footer?.endRefreshing()
            tableView.mj_footer = nil
            return
        }
        if enable {
            tableView.mj_footer = refreshFooter
        } else {
            tableView.mj_footer?.endRefreshing()
            tableView.mj_footer = nil
        }
    }

    @objc func beginFooterLoadMore() {
        guard !isEmptyString(searchText) else {
            return
        }
        guard isLoading == false else {
            return
        }
        switch config.searchType {
        case .chat:
            requestChatMessages(isLoadMore: true)
        case .channelUnjoined:
            requestUnjoinedChannels(isLoadMore: true)
        default:
            tableView.mj_footer?.endRefreshing()
        }
    }

    func requestChatMessages(isLoadMore: Bool) {
        guard let searchText else {
            return
        }
        if isLoadMore {
            isLoading = true
        }
        let offset = isLoadMore ? models.count : 0
        Task { [weak self] in
            guard let self else { return }
            let chatMsgs = await self.manager.searchChatMsg(
                text: searchText,
                limit: searchLimit,
                offset: offset
            )
            await MainActor.run {
                guard self.searchText == searchText else {
                    if isLoadMore {
                        self.tableView.mj_footer?.endRefreshing()
                        self.isLoading = false
                    }
                    return
                }
                if isLoadMore {
                    self.models.append(contentsOf: chatMsgs)
                } else {
                    self.models = chatMsgs
                }
                self.reloadData()
                self.tableView.mj_footer?.endRefreshing()
                self.enableLoadMore(enable: chatMsgs.count >= self.searchLimit)
                self.isLoading = false
            }
        }
    }

    func requestUnjoinedChannels(isLoadMore: Bool) {
        guard let searchText else {
            return
        }
        if !isLoadMore {
            remoteSearchTask?.cancel()
            isLoading = false
            currentPage = 1
        }
        guard isLoading == false else {
            return
        }

        let requestPage = isLoadMore ? currentPage + 1 : 1
        isLoading = true
        remoteSearchTask = Task { [weak self] in
            guard let self else { return }
            let pageResult = await manager.searchUnjoinedChannelPage(
                text: searchText,
                page: requestPage,
                pageSize: searchLimit
            )
            guard !Task.isCancelled else { return }
            await MainActor.run {
                guard self.searchText == searchText else { return }
                self.currentPage = pageResult.page
                if isLoadMore {
                    pageResult.models.forEach { self.models.append($0) }
                } else {
                    self.models = self.prepareHandleData(models: pageResult.models)
                }
                self.reloadData()
                self.tableView.mj_footer?.endRefreshing()
                self.enableLoadMore(enable: pageResult.hasMore)
                self.isLoading = false
            }
        }
    }

    private func buildCellData() {
        if isEmptyString(searchText) {
            self.data = []
            return
        }
        if models.count <= 0 {
            self.data = [.empty]
            return
        }
        var result = [SearchResultCellType]()
        result.append(.block)
        switch config.searchType {
        case .contact:
            result.append(.contactTitle)
        case .group:
            result.append(.groupTitle)
        case .channelJoined:
            result.append(.channelJoinedTitle)
        case .channelUnjoined:
            result.append(.channelUnjoinedTitle)
        case .chat:
            result.append(.chatTitle)
        }
        for i in 0..<models.count {
            if let model = models.value(of: i),
               let cellType = buildCellType(model: model) {
                result.append(cellType)
            }
        }
        self.data = result
    }

    private func buildCellType(model: SearchBaseModel) -> SearchResultCellType? {
        if model is SearchUserModel {
            switch config.enterFrom {
            case .search:
                return .contact
            case .forward:
                return .multiContact
            }
        } else if model is SearchGroupModel {
            switch config.enterFrom {
            case .search:
                return .group
            case .forward:
                return .multiGroup
            }
        } else if model is SearchChannelModel {
            if config.searchType == .channelUnjoined {
                return .channelUnjoined
            }
            switch config.enterFrom {
            case .search:
                return .channel
            case .forward:
                return .multiChannel
            }
        } else if model is SearchChatModel {
            return .chat
        } else if model is SearchMessageModel {
            return .message
        }
        return nil
    }
}
