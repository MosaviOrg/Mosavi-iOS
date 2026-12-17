//
//  BlockListTableView+Delegate.swift
//  MOSS
//

import Foundation

extension BlockListTableView: UITableViewDataSource, UITableViewDelegate {
    var fixedCellTypes: [ContactTabCellType] {
        return [.search, .block]
    }

    private func sectionType(section: Int) -> ContactTabSectionType {
        if section == 0 {
            return .function
        }
        if noLatinData.isEmpty {
            return .latin
        }
        if section == numberOfSections - 1 {
            return .noLatin
        }
        return .latin
    }

    func numberOfSections(in tableView: UITableView) -> Int {
        var sections = 1 + userData.keys.count
        if noLatinData.count > 0 {
            sections += 1
        }
        return sections
    }

    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        let type = sectionType(section: section)
        return type.headerHeight
    }

    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        guard let header = tableView.dequeueReusableHeaderFooterView(
            withIdentifier: ContactTabUserHeader.headerIdentifier) as? ContactTabUserHeader else {
            return nil
        }
        let type = sectionType(section: section)
        switch type {
        case .function:
            return nil
        case .latin:
            let keys = Array(userData.keys)
            header.mark = String(keys[section - 1])
        case .noLatin:
            header.mark = "#"
        default:
            break
        }
        return header
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        let type = sectionType(section: section)
        switch type {
        case .function:
            return fixedCellTypes.count
        case .latin:
            if let key = Array(userData.keys).value(of: section-1),
               let data = userData[key] {
                return data.count + 1
            }
            return 0
        case .noLatin:
            return noLatinData.count + 1
        default:
            return 0
        }
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let type = sectionType(section: indexPath.section)
        switch type {
        case .function:
            let cellType = fixedCellTypes[indexPath.row]
            return cellType.cellHeight
        case .latin:
            if let key = Array(userData.keys).value(of: indexPath.section-1),
               let data = userData[key] {
                if data.count == indexPath.row {
                    return ContactTabCellType.block.cellHeight
                } else {
                    return ContactTabCellType.user.cellHeight
                }
            }
        case .noLatin:
            if noLatinData.count == indexPath.row {
                return ContactTabCellType.block.cellHeight
            } else {
                return ContactTabCellType.user.cellHeight
            }
        default:
            return 0.0
        }
        return 0.0
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let type = sectionType(section: indexPath.section)
        switch type {
        case .function:
            let cellType = fixedCellTypes[indexPath.row]
            let cell = tableView.dequeueReusableCell(withIdentifier: cellType.cellIdentifier, for: indexPath)
            if let functionCell = cell as? ContactTabFunctionCell {
                functionCell.cellType = cellType
            }
            return cell
        case .latin:
            let key = Array(userData.keys)[indexPath.section-1]
            let data = userData[key]
            let count = data?.count ?? 0
            if indexPath.row == data?.count {
                return tableView.dequeueReusableCell(withIdentifier: ContactTabCellType.block.cellIdentifier, for: indexPath)
            } else {
                let cell = tableView.dequeueReusableCell(withIdentifier: ContactTabCellType.user.cellIdentifier, for: indexPath)
                if let userCell = cell as? ContactTabUserCell {
                    userCell.userMetadata = data?.value(of: indexPath.row)
                    userCell.isLastUser = indexPath.row == count - 1
                }
                return cell
            }
        case .noLatin:
            if indexPath.row == noLatinData.count {
                return tableView.dequeueReusableCell(withIdentifier: ContactTabCellType.block.cellIdentifier, for: indexPath)
            } else {
                let cell = tableView.dequeueReusableCell(withIdentifier: ContactTabCellType.user.cellIdentifier, for: indexPath)
                if let userCell = cell as? ContactTabUserCell {
                    userCell.userMetadata = noLatinData.value(of: indexPath.row)
                    userCell.isLastUser = indexPath.row == noLatinData.count - 1
                }
                return cell
            }
        default:
            return UITableViewCell()
        }
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let type = sectionType(section: indexPath.section)
        switch type {
        case .function:
            let cellType = fixedCellTypes[indexPath.row]
            switch cellType {
            case .search:
                listDelegate?.didSelectedSearch()
            default:
                break
            }
        case .latin:
            let key = Array(userData.keys)[indexPath.section-1]
            if let entitis = userData[key], let entity = entitis.value(of: indexPath.row) {
                listDelegate?.didSelectedUser(user: entity)
            }
        case .noLatin:
            if let entity = noLatinData.value(of: indexPath.row) {
                listDelegate?.didSelectedUser(user: entity)
            }
        default:
            break
        }
    }

    func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
        let offsetY = scrollView.contentOffset.y
        let halfSearch = ContactTabBaseUI.SearchCellHeight / 2.0
        if offsetY < halfSearch {
            scrollView.setContentOffset(.init(x: 0, y: 0), animated: true)
        } else if offsetY >= halfSearch && offsetY < ContactTabBaseUI.SearchCellHeight {
            scrollView.setContentOffset(.init(x: 0, y: ContactTabBaseUI.SearchCellHeight), animated: true)
        }
    }

    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let offsetY = scrollView.contentOffset.y
        if offsetY < 0 {
            searchBackView.top = offsetY
            searchBackView.height = abs(offsetY)
        }
    }
}
