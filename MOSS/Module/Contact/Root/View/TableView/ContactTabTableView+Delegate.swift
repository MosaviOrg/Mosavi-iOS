//
//  ContactTabTableView+Delegate.swift
//  MOSS
//

import MossClientDB
import Foundation

extension ContactTabTableView: UITableViewDataSource, UITableViewDelegate {

    private func sectionType(section: Int) -> ContactTabSectionType {
        if section == 0 {
            return .function
        }
        if noLatinData.isEmpty {
            if section == numberOfSections - 1 {
                return .footer
            }
            return .latin
        } else {
            if section == numberOfSections - 1 {
                return .footer
            } else if section == numberOfSections - 2 {
                return .noLatin
            }
            return .latin
        }
    }

    /// section number
    /// 1. Function area fixed cells, is 1
    /// 2. Data area, is contactData count
    /// 3. NoLatin Data area, is 1
    func numberOfSections(in tableView: UITableView) -> Int {
        var sections = 1
        // latin contact
        sections += contactData.keys.count
        // no latin contact
        if noLatinData.count > 0 {
            sections += 1
        }
        // Footer
        sections += 1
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
            let keys = Array(contactData.keys)
            header.mark = String(keys[section - 1])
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
            let _contactData = contactData
            let keys = Array(_contactData.keys)
            if let key = keys.value(of: section-1),
               let data = _contactData[key] {
                return data.count + 1
            }
            return 0
        case .noLatin:
            return noLatinData.count + 1
        case .footer:
            return 1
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
                    return ContactTabCellType.user.cellHeight
                }
            }
        case .noLatin:
            if noLatinData.count == indexPath.row {
                return ContactTabCellType.block.cellHeight
            } else {
                return ContactTabCellType.user.cellHeight
            }
        case .footer:
            return ContactTabBaseUI.CountCellHeight
        }
        return 0.0
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let type = sectionType(section: indexPath.section)
        switch type {
        case .function:
            return configureFunctionCell(tableView, indexPath: indexPath)
        case .footer:
            return configureFooterCell(tableView, indexPath: indexPath)
        case .latin:
            return configureLatinCell(tableView, indexPath: indexPath)
        case .noLatin:
            return configureNoLatinCell(tableView, indexPath: indexPath)
        }
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let type = sectionType(section: indexPath.section)
        switch type {
        case .function:
            let cellType = fixedCellTypes[indexPath.row]
            switch cellType {
            case .search:
                enterSearchPage()
            case .newFriends:
                enterNewFriendsPage()
            case .groupChats:
                enterGroupChatsPage()
            case .channelChats:
                enterChannelChatsPage()
            default:
                break
            }
        case .latin:
            if let key = Array(contactData.keys).value(of: indexPath.section-1),
               let data = contactData[key],
               let contact = data.value(of: indexPath.row) {
                enterProfilePage(contact: contact)
            }
        case .noLatin:
            if let contact = noLatinData.value(of: indexPath.row) {
                enterProfilePage(contact: contact)
            }
        default:
            break
        }
    }

    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let offsetY = scrollView.contentOffset.y
        if offsetY < 0 {
            searchBackView.top = offsetY
            searchBackView.height = abs(offsetY)
        }
    }

    // MARK: Private
    private func configureFunctionCell(_ tableView: UITableView, indexPath: IndexPath) -> UITableViewCell {
        let cellType = fixedCellTypes[indexPath.row]
        let cell = tableView.dequeueReusableCell(withIdentifier: cellType.cellIdentifier, for: indexPath)
        if let functionCell = cell as? ContactTabFunctionCell {
            functionCell.cellType = cellType
            switch cellType {
            case .newFriends:
                functionCell.badge = .number(newFriendsBadgeCount)
            case .groupChats:
                functionCell.badge = groupNotificationBadgeCount > 0 ? .dot : .none
            case .channelChats:
                functionCell.badge = channelNotificationBadgeCount > 0 ? .dot : .none
            default:
                functionCell.badge = .none
            }
        } else if let searchCell = cell as? ContactTabSearchCell {
            searchCell.updateUI()
        }
        return cell
    }

    private func configureFooterCell(_ tableView: UITableView, indexPath: IndexPath) -> UITableViewCell {
        let cellType = ContactTabCellType.userCount
        let cell = tableView.dequeueReusableCell(withIdentifier: cellType.cellIdentifier, for: indexPath)

        if let countCell = cell as? ContactTabUserCountCell {
            var count = noLatinData.count
            contactData.values.forEach { entities in
                count += entities.count
            }
            countCell.count = count
        }
        return cell
    }

    private func configureLatinCell(_ tableView: UITableView, indexPath: IndexPath) -> UITableViewCell {
        guard let key = Array(contactData.keys).value(of: indexPath.section-1),
              let data = contactData[key] else {
            return UITableViewCell()
        }

        return configureUserCell(tableView, indexPath: indexPath, data: data)
    }

    private func configureNoLatinCell(_ tableView: UITableView, indexPath: IndexPath) -> UITableViewCell {
        return configureUserCell(tableView, indexPath: indexPath, data: noLatinData)
    }

    private func configureUserCell(_ tableView: UITableView, indexPath: IndexPath, data: [ContactEntity]) -> UITableViewCell {
        let count = data.count
        if indexPath.row == count {
            let cell = tableView.dequeueReusableCell(withIdentifier: ContactTabCellType.block.cellIdentifier, for: indexPath)
            return cell
        }
        let cell = tableView.dequeueReusableCell(withIdentifier: ContactTabCellType.user.cellIdentifier, for: indexPath)
        if let userCell = cell as? ContactTabUserCell {
            let contactEntity = data.value(of: indexPath.row)
            if contactEntity?.pubkey == manager?.teamEntity?.id {
                // Update team cell by team metadata
                userCell.teamEntity = manager?.teamEntity
            } else {
                userCell.contactEntity = contactEntity
            }
            userCell.isLastUser = indexPath.row == count - 1
        }
        return cell
    }
}
