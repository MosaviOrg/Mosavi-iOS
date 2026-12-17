//
//  ContactListTableView+Delegate.swift
//  MOSS
//

import MossClientDB
import Foundation

extension ContactListTableView: UITableViewDataSource, UITableViewDelegate {
    var fixedCellTypes: [ContactTabCellType] {
        return [.search, .block]
    }

    func sectionType(section: Int) -> ContactTabSectionType {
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

    /// section number
    /// 1. Function area fixed cells, is 1
    /// 2. Data area, is contactData count
    /// 3. NoLatin Data area, is 1
    func numberOfSections(in tableView: UITableView) -> Int {
        var sections = 1 + contactData.keys.count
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
        case .function, .footer:
            return nil
        case .latin:
            if let key = Array(contactData.keys).value(of: section - 1) {
                header.mark = String(key)
            }
        case .noLatin:
            header.mark = "#"
        }
        return header
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        let type = sectionType(section: section)
        switch type {
        case .function:
            return fixedCellTypes.count
        case .latin:
            if let key = Array(contactData.keys).value(of: section-1),
               let data = contactData[key] {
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
            if let key = Array(contactData.keys).value(of: indexPath.section-1),
               let data = contactData[key] {
                if data.count == indexPath.row {
                    return ContactTabCellType.block.cellHeight
                } else {
                    return viewType.userCellType.cellHeight
                }
            }
        case .noLatin:
            if noLatinData.count == indexPath.row {
                return ContactTabCellType.block.cellHeight
            } else {
                return viewType.userCellType.cellHeight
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
            guard let key = Array(contactData.keys).value(of: indexPath.section - 1),
                  let data = contactData[key] else {
                return UITableViewCell()
            }
            return dequeueUserCell(tableView, indexPath, data)
        case .noLatin:
            return dequeueUserCell(tableView, indexPath, noLatinData)
        default:
            return UITableViewCell()
        }
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        didSelectCell(indexPath: indexPath)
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

    private func dequeueUserCell(_ tableView: UITableView, _ indexPath: IndexPath, _ data: [ContactEntity]) -> UITableViewCell {
        if indexPath.row == data.count {
            return tableView.dequeueReusableCell(withIdentifier: ContactTabCellType.block.cellIdentifier, for: indexPath)
        }
        let cell = tableView.dequeueReusableCell(withIdentifier: viewType.userCellType.cellIdentifier, for: indexPath)
        if let userCell = cell as? ContactTabUserCell {
            userCell.contactEntity = data.value(of: indexPath.row)
            userCell.isLastUser = indexPath.row == data.count - 1
        }
        if let multiCell = cell as? ContactTabMultiSelectUserCell {
            multiCell.contactEntity = data.value(of: indexPath.row)
            multiCell.isLastUser = indexPath.row == data.count - 1
        }
        return cell
    }
}
