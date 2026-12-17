//
//  SearchMoreViewController+Delegate.swift
//  MOSS
//

import MossClientUI
import Foundation

extension SearchMoreViewController: UITableViewDataSource, UITableViewDelegate {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return data.count
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let cellType = data.value(of: indexPath.row)
        return cellType?.cellHeight ?? 0
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cellType = data.value(of: indexPath.row)
        if let cellType {
            let cell = tableView.dequeueReusableCell(withIdentifier: cellType.cellIdentifier, for: indexPath)
            if let titleCell = cell as? SearchResultTitleCell {
                titleCell.cellType = cellType
            } else if let bizCell = cell as? SearchResultBizCell {
                let baseModel = searchBaseModel(for: indexPath)
                bizCell.baseModel = baseModel
                bizCell.isLastCell = baseModel == models.last
                bizCell.updateUI()
            }
            return cell
        }
        return UITableViewCell()
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        guard let cell = tableView.cellForRow(at: indexPath),
              let baseModel = searchBaseModel(for: indexPath) else {
            return
        }
        switch config.enterFrom {
        case .search:
            delegate?.searchMore(self, didSelectModel: baseModel)
        case .forward:
            guard baseModel.multiSelectState != .disable,
                  baseModel.multiSelectState != .disabledUnselected else {
                return
            }
            if let multiContactCell = cell as? SearchResultMultiContactCell,
               delegate?.searchMore(self, modeleSelectable: baseModel) == true {
                multiContactCell.didSelectedCell()
                delegate?.searchMore(self, didSelectModel: baseModel)
            }
        }
    }

    private func searchBaseModel(for indexPath: IndexPath) -> SearchBaseModel? {
        let cellType = data.value(of: indexPath.row)
        if cellType?.isBiz == true {
            let modelIndex = indexPath.row - 2
            return models.value(of: modelIndex)
        }
        return nil
    }
}
