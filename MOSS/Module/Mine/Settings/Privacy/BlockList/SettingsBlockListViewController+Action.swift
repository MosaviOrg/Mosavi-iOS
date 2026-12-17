//
//  SettingsBlockListViewController+Action.swift
//  MOSS
//

import Foundation
import SnapKit
import MossKit

extension SettingsBlockListViewController {

    func beginSearch() {
        tableView.showIndicator(show: false)
        searchBar.isHidden = false
        searchBar.becomeFirstResponder()
        UIView.animate(withDuration: 0.25) {
            self.searchBar.setShowsCancelButton(true, animated: true)
            self.searchBar.snp.remakeConstraints { make in
                make.left.right.equalToSuperview()
                make.height.equalTo(ContactTabBaseUI.SearchCellHeight)
                make.top.equalToSuperview()
            }
            self.tableView.snp.remakeConstraints { make in
                make.left.right.bottom.equalToSuperview()
                make.top.equalToSuperview().offset(SAFE_AREA_INSETS.top)
            }
            self.searchBar.alpha = 1.0
            self.navigationController?.navigationBar.alpha = 0.0
            self.resultView?.isHidden = false
            self.view.layoutIfNeeded()
        }
    }

    func endSearch() {
        guard let navigationBar = nx_navigationBar else {
            return
        }
        tableView.showIndicator(show: true)
        searchBar.text = nil
        searchBar.resignFirstResponder()
        UIView.animate(withDuration: 0.25) {
            self.searchBar.setShowsCancelButton(false, animated: true)
            self.searchBar.snp.remakeConstraints { make in
                make.left.right.equalToSuperview()
                make.height.equalTo(ContactTabBaseUI.SearchCellHeight)
                make.top.equalTo(navigationBar.snp.bottom)
            }
            self.tableView.snp.remakeConstraints { make in
                make.left.right.bottom.equalToSuperview()
                make.top.equalTo(navigationBar.snp.bottom)
            }
            self.searchBar.alpha = 0.0
            self.resultView?.isHidden = true
            self.navigationController?.navigationBar.alpha = 1.0
            self.view.layoutIfNeeded()
        } completion: { _ in
            self.searchBar.isHidden = true
        }
    }

    func enterUserProfile(userPubkey: String) {
        ContactServiceInstance()?.pushContactProfile(with: userPubkey)
    }
}
