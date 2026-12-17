//
//  SearchAllRootViewController.swift
//  MOSS
//

import Foundation
import SnapKit
import MossKit

class SearchAllRootViewController: SearchRootBaseViewController {

    private let searchThrottler = Throttler(
        interval: 0.8,
        options: ThrottleOptions(leading: true, trailing: true)
    )
    private var remoteSearchTask: Task<Void, Never>?

    override func beginSearch() {
        guard let searchText else { return }
        requestLocalSearch(text: searchText)
        searchThrottler.throttle { [weak self] in
            self?.requestUnjoinedChannels(text: searchText)
        }
    }

    override func clearSearch() {
        searchThrottler.cancel()
        remoteSearchTask?.cancel()
        remoteSearchTask = nil
        super.clearSearch()
    }

    private func requestLocalSearch(text searchText: String) {
        manager.searchLocalAll(text: searchText) { [weak self] localResult in
            guard let self else { return }
            guard self.searchText == searchText else { return }
            self.resultView.searchText = searchText
            self.resultView.updateResult(
                contacts: localResult.contacts,
                groups: localResult.groups,
                channels: localResult.channels,
                chatMsgs: localResult.chatMsgs
            )
            self.resultView.reloadData()
        }
    }

    private func requestUnjoinedChannels(text searchText: String) {
        remoteSearchTask?.cancel()
        remoteSearchTask = Task { [weak self] in
            guard let self else { return }
            let unjoinedChannelModels = await self.manager.searchUnjoinedChannels(text: searchText)
            guard !Task.isCancelled else { return }
            await MainActor.run {
                guard self.searchText == searchText else { return }
                self.resultView.unjoinedChannelModels = unjoinedChannelModels
                self.resultView.reloadData()
            }
        }
    }

    override func searchResultView(_ resultView: SearchRootResultView, didSelectModel model: SearchBaseModel) {
        SearchService.handleSearchModel(model: model)
    }

    override func searchMore(_ viewController: SearchMoreViewController, didSelectModel model: SearchBaseModel) {
        SearchService.handleSearchModel(model: model)
    }
}
