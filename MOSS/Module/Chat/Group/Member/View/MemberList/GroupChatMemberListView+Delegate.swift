//
//  GroupChatMemberListView+Delegate.swift
//  MOSS
//

import Foundation

extension GroupChatMemberListView: UITableViewDataSource, UITableViewDelegate {
    enum Layout {
        static let mentionAllFooterSpacing: CGFloat = 8.0
    }

    var fixedCellTypes: [ChatMemberListCellType] {
        var result: [ChatMemberListCellType] = []
        result.append(.search)
        // Admins and the owner support mentionAll
        let role = selfMemberEntity?.role
        if viewType == .mention && (role == .owner || role == .admin) {
            result.append(.mentionAll)
        }
        return result
    }

    func numberOfSections(in tableView: UITableView) -> Int {
        return 2
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 {
            return fixedCellTypes.count
        }
        return memberData.count
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        var cellType: ChatMemberListCellType
        if indexPath.section == 0 {
            cellType = fixedCellTypes[indexPath.row]
        } else {
            cellType = .user
        }
        return cellType.cellHeight
    }

    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        guard shouldShowMentionAllFooter(in: section) else {
            return .leastNormalMagnitude
        }
        return Layout.mentionAllFooterSpacing
    }

    func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? {
        guard shouldShowMentionAllFooter(in: section) else {
            return nil
        }
        let view = UIView()
        view.backgroundColor = .bgColorPage
        return view
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        var cellType: ChatMemberListCellType
        if indexPath.section == 0 {
            cellType = fixedCellTypes[indexPath.row]
        } else {
            cellType = .user
        }
        let cell = tableView.dequeueReusableCell(withIdentifier: cellType.cellIdentifier, for: indexPath)
        if let userCell = cell as? ChatMemberListUserCell {
            userCell.model = memberData.value(of: indexPath.row)
            switch viewType {
            case .remove:
                userCell.layoutStyle = .removable
            case .mention, .transfer:
                userCell.layoutStyle = .readonly
            case .groupCall, .groupAdmin:
                userCell.layoutStyle = .selectable
            }
        }
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let cell = tableView.cellForRow(at: indexPath)
        if indexPath.section == 0 {
            let cellType = fixedCellTypes[indexPath.row]
            switch cellType {
            case .search:
                delegate?.didSelectedSearch()
            case .mentionAll:
                delegate?.didSelectedMentionAll()
            default:
                break
            }
        } else {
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

    private func shouldShowMentionAllFooter(in section: Int) -> Bool {
        guard section == 0 else {
            return false
        }
        return fixedCellTypes.contains(.mentionAll)
    }
}
