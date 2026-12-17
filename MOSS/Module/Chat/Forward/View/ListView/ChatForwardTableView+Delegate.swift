//
//  ChatForwardTableView+Delegate.swift
//  MOSS
//

import Foundation

extension ChatForwardTableView: UITableViewDataSource, UITableViewDelegate {

    private func cellType(section: Int) -> ChatForwardCellType {
        return sectionType[section]
    }

    private func sectionData(section: Int) -> [ForwardChatModel]? {
        let type = cellType(section: section)

        if type == .stickyChat {
            if stickyChatData.count > StickyChatLimit {
                if showSticky {
                    // Show all sticky if user enable show
                    return stickyChatData
                } else {
                    return []
                }
            } else {
                // Always show sticky if count between [1, 6]
                return stickyChatData
            }
        } else if type == .chat {
            return chatData
        }

        return nil
    }

    /// Return chat model of indexPath maybe nil
    private func chatModel(of indexPath: IndexPath) -> ForwardChatModel? {
        guard let sectionData = sectionData(section: indexPath.section) else {
            return nil
        }
        let model = sectionData.value(of: indexPath.item)
        return model
    }

    // MARK: DataSource

    func numberOfSections(in tableView: UITableView) -> Int {
        return sectionType.count
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if let data = sectionData(section: section) {
            return data.count
        }
        return 1
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let type = cellType(section: indexPath.section)
        return type.cellHeight
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let type = cellType(section: indexPath.section)
        let cell = tableView.dequeueReusableCell(withIdentifier: type.cellIdentifier, for: indexPath)
        switch type {
        case .contact, .group, .channel:
            if let menuCell = cell as? ChatForwardListMenuCell {
                menuCell.cellType = type
            }
        case .chat, .stickyChat:
            if let chatCell = cell as? ChatForwardListCell {
                chatCell.forwardModel = chatModel(of: indexPath)
                chatCell.updateUI(isSticky: type == .stickyChat)
            }
        default: break
        }
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let type = cellType(section: indexPath.section)
        switch type {
        case .chat, .stickyChat:
            didSelectChat(indexPath: indexPath)
        case .search:
            didSelectSearch()
        case .contact:
            didSelectContact()
        case .group:
            didSelectGroup()
        case .channel:
            didSelectChannel()
        case .header:
            // do nothing
            break
        }
    }

    // MARK: Footer
    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        let type = cellType(section: section)
        // Sticky data, only show sticky footer when chat beyond limit
        if type == .stickyChat && stickyChatData.count > StickyChatLimit {
            return ChatTabBaseUI.Cell.stickyHeight
        }
        return 0.0
    }

    func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? {
        let footer = tableView.dequeueReusableHeaderFooterView(withIdentifier: ChatTabStickyFooterView.footerIdentifier)
        if let stickyFooter = footer as? ChatTabStickyFooterView {
            stickyFooter.stickyCount = stickyChatData.count
            stickyFooter.showSticky = showSticky
            stickyFooter.tapAction = { [weak self, weak tableView] in
                guard let self else { return }
                self.toggleSticky()
                tableView?.reloadSections([section], with: .automatic)
            }
        }
        return footer
    }

    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let offsetY = scrollView.contentOffset.y
        if offsetY < 0 {
            searchBackView.top = offsetY
            searchBackView.height = abs(offsetY)
        }
    }
}
