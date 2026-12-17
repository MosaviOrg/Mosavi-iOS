//
//  SearchRootResultView+Action.swift
//  MOSS
//

import MossKit

extension SearchRootResultView {
    func didSelectModel(indexPath: IndexPath) {
        guard let cell = tableView.cellForRow(at: indexPath),
              let baseModel = searchBaseModel(for: indexPath) else {
            return
        }
        switch viewType {
        case .normal:
            delegate?.searchResultView(self, didSelectModel: baseModel)
        case .multiSelect:
            guard baseModel.multiSelectState != .disable,
                  baseModel.multiSelectState != .disabledUnselected else {
                return
            }
            if let multiContactCell = cell as? SearchResultMultiContactCell,
                delegate?.searchResultView(self, modeleSelectable: baseModel) == true {
                multiContactCell.didSelectedCell()
                delegate?.searchResultView(self, didSelectModel: baseModel)
            }
        }
    }
}
