//
//  GenericSearchResultView+Data.swift
//  MOSS
//

import MossKit

extension GenericSearchResultView {
    func beginSearch(text: String) {
        searchText = text
        switch config.searchType {
        case .contact:
            manager.searchContact(text: text) { [weak self] models in
                guard let self else { return }
                self.models = prepareHandleData(models: models)
                reloadData()
            }
        case .block:
            manager.searchBlockList(text: text) { [weak self] models in
                guard let self else { return }
                self.models = models
                reloadData()
            }
        case .contactGroup:
            manager.searchGroupInContacts(text: text) { [weak self] models in
                guard let self else { return }
                self.models = prepareHandleData(models: models)
                reloadData()
            }
        case .forwardGroup:
            manager.searchJoiningGroupsInContacts(text: text) { [weak self] models in
                guard let self else { return }
                self.models = prepareHandleData(models: models)
                reloadData()
            }
        case .contactChannel:
            manager.searchChannelInContacts(text: text) { [weak self] models in
                guard let self else { return }
                self.models = prepareHandleData(models: models)
                reloadData()
            }
        case .forwardChannel:
            manager.searchJoiningChannelsInContacts(text: text) { [weak self] models in
                guard let self else { return }
                self.models = prepareHandleData(models: models)
                reloadData()
            }
        }
    }

    func clearSearch() {
        searchText = nil
        models.removeAll()
        reloadData()
    }

    func reloadData() {
        if isEmptyString(searchText) {
            initView.isHidden = false
            tableView.isHidden = true
        } else {
            initView.isHidden = true
            tableView.isHidden = false
        }
        tableView.reloadData()
    }

    private func prepareHandleData(models: [SearchBaseModel]) -> [SearchBaseModel] {
        guard config.viewType == .multiSelect else {
            return models
        }
        models.forEach { model in
            if model.isDisabled {
                model.multiSelectState = .disable
            } else if config.prepareUserSelect?(model.chatID) == true {
                model.multiSelectState = .select
            } else {
                model.multiSelectState = .unselect
            }
        }
        return models
    }

}
