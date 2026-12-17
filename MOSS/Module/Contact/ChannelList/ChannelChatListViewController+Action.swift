//
//  ChannelChatListViewController+Action.swift
//  MOSS
//

import MossClientDB
import Foundation
import MossKit
import NXNavigationExtension
import SnapKit
import UIKit

extension ChannelChatListViewController {
    @objc
    func notificationButtonAction() {
        ChatServiceInstance()?.enterChannelNotificationPage()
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
                make.height.equalTo(ChannelChatListBaseUI.SearchCellHeight)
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
        guard let nx_navigationBar else { return }
        searchBar.text = nil
        searchBar.resignFirstResponder()
        hideNavigationBar = false
        nx_setNeedsNavigationBarAppearanceUpdate()
        UIView.animate(withDuration: 0.25) {
            self.searchBar.setShowsCancelButton(false, animated: true)
            self.searchBar.snp.remakeConstraints { make in
                make.left.right.equalToSuperview()
                make.height.equalTo(ChannelChatListBaseUI.SearchCellHeight)
                make.top.equalTo(nx_navigationBar.snp.bottom)
            }
            self.tableView.snp.remakeConstraints { make in
                make.top.equalTo(nx_navigationBar.snp.bottom)
                make.left.right.equalToSuperview()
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

    func didSelectChannel(indexPath: IndexPath) {
        guard let entity = channelEntities.value(of: indexPath.row - 1) else { return }
        enterChannelChatPage(channelId: entity.id)
    }

    func didSelectMultiChannel(indexPath: IndexPath) {
        guard let cell = tableView.cellForRow(at: indexPath) as? ChannelChatListMultiChannelCell,
              let channelEntity = cell.channelEntity else {
            return
        }
        guard channelEntity.multiSelectState != .disable else {
            return
        }
        if config.checkChannelSelect?(channelEntity.id) == true {
            cell.didSelectedCell()
            config.completeChannelSelect?(channelEntity.id)
        }
    }

    func didSelectSearchChannel(channelId: String) {
        switch config.enterFrom {
        case .contactTab:
            enterChannelChatPage(channelId: channelId)
        case .forward:
            guard ChannelMetadataOpr.shared.find(id: channelId)?.multiSelectDisableReason == nil else {
                return
            }
            if config.checkChannelSelect?(channelId) == true {
                let findChannel = channelEntities.first { $0.id == channelId }
                findChannel?.reverseMultiSelectState()
                tableView.reloadData()
                config.completeChannelSelect?(channelId)
            }
        }
    }

    func enterChannelChatPage(channelId: String) {
        let config = PushMessageConfiguration(chatId: channelId)
        ChatServiceInstance()?.pushChatMessage(config: config)
    }
}
