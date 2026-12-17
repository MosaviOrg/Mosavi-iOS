//
//  ChatTabTableView+Delegate.swift
//  MOSS
//

import Foundation

extension ChatTabTableView: UITableViewDataSource, UITableViewDelegate {

    private func cellType(section: Int) -> ChatTabCellType {
        if section == 0 {
            return .search
        }
        return .chat
    }

    /// Return section -> ``ChatModel`` datasource
    private func sectionData(section: Int) -> [ChatModel]? {
        if section == 1 {
            if stickyChatData.count > StickyChatLimit {
                if showSticky {
                    // Show all sticky if user enable show
                    return stickyChatData
                } else {
                    // showSticky may be false while a sticky conversation still has unread messages
                    // Those stickyChats need to be shown
                    return stickyUnreadChatData
                }
            } else if stickyChatData.count > 0 {
                // Always show sticky if count between [1, 6]
                return stickyChatData
            } else {
                // If there is no stickyChat, the section shows chatData by default
                return chatData
            }
        } else if section == 2 {
            return chatData
        }
        return nil
    }
    
    /// Return chat model of indexPath maybe nil
    private func chatModel(of indexPath: IndexPath) -> ChatModel? {
        guard let sectionData = sectionData(section: indexPath.section) else {
            return nil
        }
        let model = sectionData.value(of: indexPath.item)
        return model
    }

    // MARK: DataSource

    /// ChatTab cell display has three cases
    /// 1. No pinned conversations: section=1 or 2, 0=search, 1=regular conversations
    /// 2. Pinned conversations, not collapsed by the user: section=1, 2 or 3, 0=search, 1=pinned, 2=regular
    ///     a. Fewer than 7 pinned: section 1 shows no footer
    ///     b. More than 6 pinned: section 1 shows a footer
    /// 3. More than 6 pinned and collapsed by the user: section=1, 2 or 3
    func numberOfSections(in tableView: UITableView) -> Int {
        var sections = 1
        sections += stickyChatData.count > 0 ? 1 : 0
        sections += chatData.count > 0 ? 1 : 0
        return sections
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 {
            return 1
        }
        return sectionData(section: section)?.count ?? 0
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let type = cellType(section: indexPath.section)
        return type.cellHeight
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let type = cellType(section: indexPath.section)
        let cell = tableView.dequeueReusableCell(withIdentifier: type.cellIdentifier, for: indexPath)
        switch type {
        case .search:
            break
        case .chat:
            if let chatCell = cell as? ChatTabChatCell {
                let model = chatModel(of: indexPath)
                chatCell.updateModel(model: model)
                if let model {
                    manager?.loadLastMsgIfNeeded(model: model)
                }
            }
        }
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let type = cellType(section: indexPath.section)
        switch type {
        case .search:
            viewDelegate?.didSelectedSearch()
        case .chat:
            if let model = chatModel(of: indexPath) {
                viewDelegate?.didSelectedChat(chat: model)
            }
        }
    }

    // MARK: Footer
    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        let type = cellType(section: section)
        if type == .search {
            return 0.0
        }
        // Sticky data, only show sticky footer when chat beyond limit
        if section == 1 && stickyChatData.count > StickyChatLimit {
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
                let isSticky = !showSticky
                viewDelegate?.didSelectedSticky(isSticky: isSticky)
                tableView?.reloadSections([section], with: .automatic)
            }
        }
        return footer
    }

    // MARK: Swipe action
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let type = cellType(section: indexPath.section)
        guard type == .chat else {
            return nil
        }
        guard let model = chatModel(of: indexPath) else {
            return nil
        }
        // Find cell SwipeAction view
        if let cell = tableView.cellForRow(at: indexPath) {
            if let swipeView = cell.superview?.subviews.first,
               let swipeActionPullViewClass = NSClassFromString("UISwipeActionPullView"),
               swipeView.isKind(of: swipeActionPullViewClass) {
                // Remove the UIButton manually added on top
                swipeView.removeAllSubviews(except: "UISwipeActionStandardButton")
            }
        }
        return trailingSwipeActionsConfiguration(model: model)
    }

    // MARK: UIScrollViewDelegate
//    func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
//        let offsetY = scrollView.contentOffset.y
//        let searchHeight = ChatTabBaseUI.Cell.searchHeight
//        let halfHeight = searchHeight / 2.0
//        if offsetY < halfHeight {
//            scrollView.setContentOffset(.init(x: 0, y: 0), animated: true)
//        } else if offsetY >= halfHeight && offsetY < searchHeight {
//            scrollView.setContentOffset(.init(x: 0, y: searchHeight), animated: true)
//        }
//    }

    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let offsetY = scrollView.contentOffset.y
        if offsetY < 0 {
            searchBackView.top = offsetY
            searchBackView.height = abs(offsetY)
        }
    }
}

extension ChatTabTableView {
    static var showConfirmHide = false
    static var showConfirmDelete = false
    private func handleHideDeleteAction(model: ChatModel, completionHandler: @escaping (Bool) -> Void) -> Bool {
        if !Self.showConfirmHide && !Self.showConfirmDelete {
            return false
        }
        completionHandler(true)
        if Self.showConfirmHide {
            viewDelegate?.didSelectedHide(chat: model)
        } else if Self.showConfirmDelete {
            viewDelegate?.didSelectedDelete(chat: model)
        }
        return true
    }

    private func trailingSwipeActionsConfiguration(model: ChatModel) -> UISwipeActionsConfiguration {
        Self.showConfirmHide = false
        Self.showConfirmDelete = false
        // Read & Unread
        let readTitle = model.badgeCount > 0 ? "chats_item_slides_read".localized : "chats_item_slides_unread".localized
        let readAction = UIContextualAction(style: .normal,
                                            title: readTitle) { [weak self] (_, _, completionHandler) in
            let result = self?.handleHideDeleteAction(model: model, completionHandler: completionHandler)
            if result == false {
                self?.viewDelegate?.didSelectedRead(chat: model)
                completionHandler(true)
            }
        }
        readAction.backgroundColor = .brand7
        // Hide
        let hideAction = UIContextualAction(style: .normal,
                                            title: "chats_item_slides_hide".localized) { [weak self] (_, view, completionHandler) in
            let result = self?.handleHideDeleteAction(model: model, completionHandler: completionHandler)
            if result == false {
                self?.showConfirmHide(model: model, view: view, completionHandler: completionHandler)
            }
        }
        hideAction.backgroundColor = .warning5
        // Delete
        let deleteAction = UIContextualAction(style: .destructive,
                                              title: "chats_item_slides_delete".localized) { [weak self] (_, view, completionHandler) in
            let result = self?.handleHideDeleteAction(model: model, completionHandler: completionHandler)
            if result == false {
                self?.showConfirmDelete(model: model, view: view, completionHandler: completionHandler)
            }
        }
        deleteAction.backgroundColor = .error6
        let configuration = UISwipeActionsConfiguration(actions: [deleteAction, hideAction, readAction])
        configuration.performsFirstActionWithFullSwipe = false
        return configuration
    }

    private func showConfirmHide(model: ChatModel, view: UIView, completionHandler: @escaping (Bool) -> Void) {
        guard let superview = view.superview else {
            completionHandler(true)
            return
        }
        let button = UIButton(frame: view.frame)
        button.setTitle("chats_item_slides_hide_confirm".localized, for: .normal)
        button.backgroundColor = .warning5
        button.addActionBlock { [weak self] _ in
            self?.viewDelegate?.didSelectedHide(chat: model)
            completionHandler(true)
        }
        superview.addSubview(button)
        Self.showConfirmHide = true
        UIView.animate(withDuration: 0.25) {
            button.left = 0.0
            button.width = superview.width
        }
    }

    private func showConfirmDelete(model: ChatModel, view: UIView, completionHandler: @escaping (Bool) -> Void) {
        guard let superview = view.superview else {
            completionHandler(true)
            return
        }
        let x = superview.width - view.height
        let button = UIButton(frame: .init(x: x, y: 0, width: view.width, height: view.height))
        button.setTitle("chats_item_slides_delete_confirm".localized, for: .normal)
        button.backgroundColor = .error6
        button.addActionBlock { [weak self] _ in
            self?.viewDelegate?.didSelectedDelete(chat: model)
            completionHandler(true)
        }
        superview.addSubview(button)
        Self.showConfirmDelete = true
        UIView.animate(withDuration: 0.25) {
            button.left = 0.0
            button.width = superview.width
        }
    }
}
