//
//  BaseChannelMemberListViewController+Action.swift
//  MOSS
//

import MossKit
import SnapKit

extension BaseChannelMemberListViewController {
    func beginSearch() {
        searchBar.isHidden = false
        searchBar.becomeFirstResponder()
        view.bringSubviewToFront(searchView)
        view.bringSubviewToFront(searchBar)
        navigationController?.navigationBar.isHidden = true
        nx_navigationBar?.isHidden = true
        UIView.animate(withDuration: 0.25) {
            self.searchBar.setShowsCancelButton(true, animated: true)
            self.searchBar.snp.remakeConstraints { make in
                make.top.equalToSuperview().offset(SAFE_AREA_INSETS.top)
                make.left.right.equalToSuperview()
                make.height.equalTo(ChatBaseUI.Member.SearchCellHeight)
            }
            self.searchEntryView.snp.remakeConstraints { make in
                make.top.equalToSuperview().offset(SAFE_AREA_INSETS.top)
                make.left.right.equalToSuperview()
                make.height.equalTo(ChatBaseUI.Member.SearchCellHeight)
            }
            self.remakeMemberListConstraints()
            self.searchBar.alpha = 1.0
            self.searchView.isHidden = false
            self.view.layoutIfNeeded()
        }
    }

    func endSearch() {
        searchBar.text = nil
        searchBar.resignFirstResponder()
        navigationController?.navigationBar.isHidden = false
        nx_navigationBar?.isHidden = false
        UIView.animate(withDuration: 0.25) {
            self.searchBar.setShowsCancelButton(false, animated: true)
            self.searchBar.snp.remakeConstraints { make in
                if let nxNavigationBar = self.nx_navigationBar {
                    make.top.equalTo(nxNavigationBar.snp.bottom)
                }
                make.left.right.equalToSuperview()
                make.height.equalTo(ChatBaseUI.Member.SearchCellHeight)
            }
            self.searchEntryView.snp.remakeConstraints { make in
                if let nxNavigationBar = self.nx_navigationBar {
                    make.top.equalTo(nxNavigationBar.snp.bottom)
                }
                make.left.right.equalToSuperview()
                make.height.equalTo(ChatBaseUI.Member.SearchCellHeight)
            }
            self.remakeMemberListConstraints()
            self.searchBar.alpha = 0.0
            self.searchView.isHidden = true
            self.view.layoutIfNeeded()
        } completion: { _ in
            self.searchBar.isHidden = true
        }
    }
}
