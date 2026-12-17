//
//  GroupMemberMultiSelectViewController+Action.swift
//  MOSS
//

import MossKit
import SnapKit

extension GroupMemberMultiSelectViewController {

    func beginSearch() {
        searchBar.isHidden = false
        searchBar.becomeFirstResponder()
        navigationController?.navigationBar.isHidden = true
        nx_navigationBar?.isHidden = true
        // Search mode uses the full results area; the fixed tip is restored after search is cancelled.
        memberListFixedHeaderView?.isHidden = true
        UIView.animate(withDuration: 0.25) {
            self.searchBar.setShowsCancelButton(true, animated: true)
            self.searchBar.snp.remakeConstraints { make in
                make.left.right.equalToSuperview()
                make.height.equalTo(ChatBaseUI.Member.SearchCellHeight)
                make.top.equalToSuperview().offset(SAFE_AREA_INSETS.top)
            }
            self.memberView.snp.remakeConstraints { make in
                make.left.right.equalToSuperview()
                make.bottom.equalTo(self.bottomBackView.snp.top)
                make.top.equalToSuperview().offset(SAFE_AREA_INSETS.top)
            }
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
        memberListFixedHeaderView?.isHidden = false
        UIView.animate(withDuration: 0.25) {
            self.searchBar.setShowsCancelButton(false, animated: true)
            self.searchBar.snp.remakeConstraints { make in
                make.left.right.equalToSuperview()
                make.height.equalTo(ChatBaseUI.Member.SearchCellHeight)
                if let nx_navigationBar = self.nx_navigationBar {
                    make.top.equalTo(nx_navigationBar.snp.bottom)
                }
            }
            self.memberView.snp.remakeConstraints { make in
                make.left.right.equalToSuperview()
                make.bottom.equalTo(self.bottomBackView.snp.top)
                if let memberListFixedHeaderView = self.memberListFixedHeaderView {
                    make.top.equalTo(memberListFixedHeaderView.snp.bottom)
                } else if let nx_navigationBar = self.nx_navigationBar {
                    make.top.equalTo(nx_navigationBar.snp.bottom)
                }
            }
            self.searchBar.alpha = 0.0
            self.searchView.isHidden = true
            self.view.layoutIfNeeded()
        } completion: { _ in
            self.searchBar.isHidden = true
        }
    }
}
