//
//  ChatAddMemberContactListView+Delegate.swift
//  MOSS
//

import Foundation

extension ChatAddMemberContactListView: UITableViewDataSource, UITableViewDelegate {
    var fixedCellTypes: [ChatMemberListCellType] {
        return [.search]
    }

    private func sectionType(section: Int) -> ChatMemberListSectionType {
        if section == 0 {
            return .function
        }
        if contactsWithoutInitial.isEmpty {
            return .latin
        }
        if section == tableView.numberOfSections - 1 {
            return .noLatin
        }
        return .latin
    }

    func numberOfSections(in tableView: UITableView) -> Int {
        var sections = 1 + contactsByInitial.keys.count
        if contactsWithoutInitial.count > 0 {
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
            withIdentifier: ChatMemberListSectionHeader.headerIdentifier) as? ChatMemberListSectionHeader else {
            return nil
        }
        let type = sectionType(section: section)
        switch type {
        case .function:
            return nil
        case .latin:
            let keys = Array(contactsByInitial.keys)
            header.mark = String(keys[section - 1])
        case .noLatin:
            header.mark = "#"
        }
        return header

    }

    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        let type = sectionType(section: section)
        return type.footerHeight
    }

    func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? {
        guard let footer = tableView.dequeueReusableHeaderFooterView(
            withIdentifier: ChatMemberListSectionHeader.headerIdentifier) as? ChatMemberListSectionHeader else {
            return nil
        }
        footer.mark = ""
        return footer
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        let type = sectionType(section: section)
        switch type {
        case .function:
            return fixedCellTypes.count
        case .latin:
            if let key = Array(contactsByInitial.keys).value(of: section - 1),
               let data = contactsByInitial[key] {
                return data.count
            }
            return 0
        case .noLatin:
            return contactsWithoutInitial.count
        }
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let type = sectionType(section: indexPath.section)
        switch type {
        case .function:
            let cellType = fixedCellTypes[indexPath.row]
            return cellType.cellHeight
        case .latin, .noLatin:
            let cellType: ChatMemberListCellType = .user
            return cellType.cellHeight
        }
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let type = sectionType(section: indexPath.section)
        switch type {
        case .function:
            let cellType = fixedCellTypes[indexPath.row]
            let cell = tableView.dequeueReusableCell(withIdentifier: cellType.cellIdentifier, for: indexPath)
            return cell
        case .latin:
            let cellType: ChatMemberListCellType = .user
            let cell = tableView.dequeueReusableCell(withIdentifier: cellType.cellIdentifier, for: indexPath)
            if let userCell = cell as? ChatMemberListUserCell,
               let key = Array(contactsByInitial.keys).value(of: indexPath.section - 1),
               let data = contactsByInitial[key] {
                userCell.model = data.value(of: indexPath.row)
            }
            return cell
        case .noLatin:
            let cellType: ChatMemberListCellType = .user
            let cell = tableView.dequeueReusableCell(withIdentifier: cellType.cellIdentifier, for: indexPath)
            if let userCell = cell as? ChatMemberListUserCell {
                userCell.model = contactsWithoutInitial.value(of: indexPath.row)
            }
            return cell
        }
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let type = sectionType(section: indexPath.section)
        let cell = tableView.cellForRow(at: indexPath)
        if type == .function {
            let cellType = fixedCellTypes[indexPath.row]
            if cellType == .search {
                delegate?.didSelectedSearch()
            }
            return
        }
        if let userCell = cell as? ChatMemberListUserCell {
            if let model = userCell.model {
                switch model.state {
                case .disable, .disabledUnselected:
                    break
                case .unselect:
                    guard delegate?.shouldSelectContact(model: model) != false else {
                        return
                    }
                    delegate?.didSelectedContact(model: model)
                case .select:
                    delegate?.didUnselectedContact(model: model)
                }
            }
            userCell.didSelectedCell()
        }
    }

    func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
        let offsetY = scrollView.contentOffset.y
        let halfSearch = ChatBaseUI.Member.SearchCellHeight / 2.0
        if offsetY < halfSearch {
            scrollView.setContentOffset(.init(x: 0, y: 0), animated: true)
        } else if offsetY >= halfSearch && offsetY < ChatBaseUI.Member.SearchCellHeight {
            scrollView.setContentOffset(.init(x: 0, y: ChatBaseUI.Member.SearchCellHeight), animated: true)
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
