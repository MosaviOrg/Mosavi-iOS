//
//  GroupChatListViewController+Action.swift
//  MOSS
//

import Foundation
import SnapKit
import MossKit
import NXNavigationExtension

extension GroupChatListViewController {
    @objc func notificationButtonAction() {
        ChatServiceInstance()?.enterGroupNotificationPage()
    }

    func beginSearch() {
        searchBar.isHidden = false
        searchBar.becomeFirstResponder()
        if config.enterFrom == .contactTab {
            navigationItem.rightBarButtonItem = nil
        }
        hideNavigationBar = true
        nx_setNeedsNavigationBarAppearanceUpdate()
        UIView.animate(withDuration: 0.25) {
            self.searchBar.setShowsCancelButton(true, animated: true)
            self.searchBar.snp.remakeConstraints { make in
                make.left.right.equalToSuperview()
                make.height.equalTo(GroupChatListBaseUI.SearchCellHeight)
                make.top.equalToSuperview().offset(SAFE_AREA_INSETS.top)
            }
            self.tableView.snp.remakeConstraints { make in
                make.left.right.equalToSuperview()
                make.top.equalToSuperview().offset(SAFE_AREA_INSETS.top)
                make.bottom.equalToSuperview().inset(self.tableViewBottomInset)
            }
            self.searchBar.alpha = 1.0
            self.resultView?.isHidden = false
            self.view.layoutIfNeeded()
        }
    }

    func endSearch() {
        guard let nx_navigationBar else {
            return
        }
        searchBar.text = nil
        searchBar.resignFirstResponder()
        hideNavigationBar = false
        nx_setNeedsNavigationBarAppearanceUpdate()
        UIView.animate(withDuration: 0.25) {
            self.searchBar.setShowsCancelButton(false, animated: true)
            self.searchBar.snp.remakeConstraints { make in
                make.left.right.equalToSuperview()
                make.height.equalTo(GroupChatListBaseUI.SearchCellHeight)
                make.top.equalTo(nx_navigationBar.snp.bottom)
            }
            self.tableView.snp.remakeConstraints { make in
                make.left.right.equalToSuperview()
                make.top.equalTo(nx_navigationBar.snp.bottom)
                make.bottom.equalToSuperview().inset(self.tableViewBottomInset)
            }
            self.searchBar.alpha = 0.0
            self.resultView?.isHidden = true
            self.view.layoutIfNeeded()
        } completion: { _ in
            self.searchBar.isHidden = true
            if self.config.enterFrom == .contactTab {
                self.navigationItem.rightBarButtonItem = UIBarButtonItem(customView: self.notificationButton)
                self.updateNotificationBadge()
            }
        }
    }

    func didSelectGroup(indexPath: IndexPath) {
        if let entity = groupEntities.value(of: indexPath.row - 1) {
            enterGroupChatPage(groupId: entity.id)
        }
    }

    func didSelectMultiGroup(indexPath: IndexPath) {
        guard let cell = tableView.cellForRow(at: indexPath),
              let multiGroupCell = cell as? GroupChatListMultiGroupCell,
              let groupEntity = multiGroupCell.groupEntity else {
            return
        }
        if config.checkGroupSelect?(groupEntity.id) == true {
            multiGroupCell.didSelectedCell()
            config.completeGroupSelect?(groupEntity.id)
        }
    }

    func didSelectSearchGroup(groupId: String) {
        switch config.enterFrom {
        case .contactTab:
            enterGroupChatPage(groupId: groupId)
        case .forward:
            if config.checkGroupSelect?(groupId) == true {
                let findGroup = groupEntities.first { $0.id == groupId }
                findGroup?.reverseMultiSelectState()
                tableView.reloadData()
                config.completeGroupSelect?(groupId)
            }
        }
    }

    func enterGroupChatPage(groupId: String) {
        let config = PushMessageConfiguration(chatId: groupId)
        ChatServiceInstance()?.pushChatMessage(config: config)
    }
}
