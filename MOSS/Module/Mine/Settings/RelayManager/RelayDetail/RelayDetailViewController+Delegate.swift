//
//  RelayDetailViewController+Delegate.swift
//  MOSS
//

import MossClientUI
import Foundation

extension RelayDetailViewController: UITableViewDataSource, UITableViewDelegate {

    func numberOfSections(in tableView: UITableView) -> Int {
        return sectionTypes.count
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        let sectionType = sectionTypes[section]
        if let cellTypes = sectionCellMap[sectionType] {
            return cellTypes.count + 1
        }
        return 0
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let sectionType = sectionTypes[indexPath.section]
        if let cellTypes = sectionCellMap[sectionType] {
            if indexPath.row >= cellTypes.count {
                return 8.0
            }
            let cellType = cellTypes[indexPath.row]
            return cellType.cellHeight
        }
        return 0
    }

    func tableView(_ tableView: UITableView, estimatedHeightForRowAt indexPath: IndexPath) -> CGFloat {
        let sectionType = sectionTypes[indexPath.section]
        if let cellTypes = sectionCellMap[sectionType] {
            if indexPath.row < cellTypes.count {
                let cellType = cellTypes[indexPath.row]
                return cellType.cellHeight
            }
        }
        return 0
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let sectionType = sectionTypes[indexPath.section]
        if let cellTypes = sectionCellMap[sectionType] {
            if indexPath.row >= cellTypes.count {
                let separatorCell = tableView.dequeueReusableCell(withIdentifier: separatorCellIdentifier, for: indexPath)
                separatorCell.contentView.backgroundColor = .clear
                separatorCell.backgroundColor = .clear
                separatorCell.selectionStyle = .none
                return separatorCell
            }
            let cellType = cellTypes[indexPath.row]
            switch cellType {
            case .profile:
                if let cell = tableView.dequeueReusableCell(withIdentifier: RelayDetailProfileCell.cellIdentifier, for: indexPath) as? RelayDetailProfileCell {
                    if let userEntity {
                        cell.avatarURL = userEntity.pictureURL
                        cell.userName = userEntity.aliasUserName
                    } else {
                        cell.avatarURL = nil
                        cell.userName = nil
                    }
                    return cell
                }
            default:
                if let cell = tableView.dequeueReusableCell(withIdentifier: RelayDetailTextCell.cellIdentifier, for: indexPath) as? RelayDetailTextCell {
                    cell.cellType = cellType
                    if let relayInfo {
                        cell.cellText = cellType.cellContent(relayInfo: relayInfo, relayURL: relayURL)
                    }
                    // Hidden last cell separatoe line in section
                    cell.hiddenSeparatorLine = (indexPath.row == cellTypes.count-1)
                    return cell
                }
            }
        }
        return UITableViewCell()
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let sectionType = sectionTypes[indexPath.section]
        if let cellTypes = sectionCellMap[sectionType] {
            if indexPath.row >= cellTypes.count {
                return
            }
            let cellType = cellTypes[indexPath.row]
            if cellType == .profile {
                if let pubkey = relayInfo?.pubkey {
                    ContactServiceInstance()?.pushContactProfile(with: pubkey)
                }
            }
        }
    }
}
