//
//  GenericSearchResultView+Delegate.swift
//  MOSS
//

import Foundation

extension GenericSearchResultView: UITableViewDataSource, UITableViewDelegate {
    var showEmptyCell: Bool {
        guard searchText != nil else {
            return false
        }
        return models.count == 0
    }

    var contactCellType: SearchResultCellType {
        switch config.viewType {
        case .normal:
            return .contact
        case .multiSelect:
            return .multiContact
        }
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if showEmptyCell {
            return 1
        }
        return models.count
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if showEmptyCell {
            return SearchBaseUI.Cell.emptyHeight
        }
        return SearchBaseUI.Cell.contactHeight
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if showEmptyCell {
            let cellType = SearchResultCellType.empty
            return tableView.dequeueReusableCell(withIdentifier: cellType.cellIdentifier, for: indexPath)
        }
        let cell = tableView.dequeueReusableCell(withIdentifier: contactCellType.cellIdentifier, for: indexPath)
        if let contactCell = cell as? SearchResultBizCell {
            let model = models.value(of: indexPath.row)
            contactCell.baseModel = model
            contactCell.isLastCell = model == models.last
            contactCell.updateUI()
        }
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if showEmptyCell {
            return
        }
        guard let model = models.value(of: indexPath.row) else {
            return
        }
        let cell = tableView.cellForRow(at: indexPath)
        switch config.viewType {
        case .normal:
            config.completeContactSelect?(model.chatID)
        case .multiSelect:
            guard model.multiSelectState != .disable,
                  model.multiSelectState != .disabledUnselected else {
                return
            }
            if let multiContactCell = cell as? SearchResultMultiContactCell,
               config.checkContactSelect?(model.chatID) == true {
                multiContactCell.didSelectedCell()
                config.completeContactSelect?(model.chatID)
            }
        }
    }
}
