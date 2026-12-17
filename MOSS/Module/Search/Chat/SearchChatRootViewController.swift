//
//  SearchChatRootViewController.swift
//  MOSS
//

class SearchChatRootViewController: SearchRootBaseViewController {

    let config: SearchChatPageConfiguration

    init(config: SearchChatPageConfiguration) {
        self.config = config
        super.init(nibName: nil, bundle: nil)
    }

    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func beginSearch() {
        guard let searchText else { return }
        manager.searchLocalJoiningChatTargets(text: searchText) { [weak self] result in
            guard let self else { return }
            guard self.searchText == searchText else { return }
            self.resultView.searchText = searchText
            self.resultView.updateResult(
                contacts: self.prepareHandleData(models: result.contacts),
                groups: self.prepareHandleData(models: result.groups),
                channels: self.prepareHandleData(models: result.channels)
            )
            self.resultView.reloadData()
        }
    }

    override var resultViewType: SearchRootResultView.ViewType {
        return .multiSelect
    }

    override func searchResultView(_ resultView: SearchRootResultView, modeleSelectable model: SearchBaseModel) -> Bool {
        guard let checkBlock = config.checkChatSelect else {
            return true
        }
        return checkBlock(model.chatID)
    }

    override func searchResultView(_ resultView: SearchRootResultView, didSelectModel model: SearchBaseModel) {
        config.completeChatSelect?(model.chatID)
    }

    override func searchMore(_ viewController: SearchMoreViewController, isModelSelected model: SearchBaseModel) -> Bool {
        guard let prepareBlock = config.prepareChatSelect else {
            return false
        }
        return prepareBlock(model.chatID)
    }

    override func searchMore(_ viewController: SearchMoreViewController, modeleSelectable model: SearchBaseModel) -> Bool {
        guard let checkBlock = config.checkChatSelect else {
            return true
        }
        return checkBlock(model.chatID)
    }

    override func searchMore(_ viewController: SearchMoreViewController, didSelectModel model: SearchBaseModel) {
        config.completeChatSelect?(model.chatID)
        // Must update resultView for data sync
        beginSearch()
    }

    private func prepareHandleData<T>(models: [T]) -> [T] where T: SearchBaseModel {
        models.forEach { model in
            if model.isDisabled {
                model.multiSelectState = .disable
            } else if config.prepareChatSelect?(model.chatID) == true {
                model.multiSelectState = .select
            } else {
                model.multiSelectState = .unselect
            }
        }
        return models
    }
}
