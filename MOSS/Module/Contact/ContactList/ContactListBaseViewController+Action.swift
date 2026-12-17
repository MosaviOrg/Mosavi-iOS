//
//  ContactListBaseViewController+Action.swift
//  MOSS
//

import MossKit
import SnapKit

extension ContactListBaseViewController {

    @objc func prepareUserSelect(pubkey: String) -> Bool {
        return config.prepareContactSelect?(pubkey) ?? false
    }

    @objc func checkContactSelect(pubkey: String) -> Bool {
        return config.checkContactSelect?(pubkey) ?? true
    }

    /// Subclass should override this method to handle list select a contact.
    @objc func listSelectedContact(pubkey: String) {}

    /// Subclass should override this method to handle search select a contact.
    @objc func searchSelectedContact(pubkey: String) {}

    @objc func beginSearch() {
        guard navigationBar != nil else {
            return
        }
        tableView.showIndicator(show: false)
        searchBar.isHidden = false
        searchBar.becomeFirstResponder()
        UIView.animate(withDuration: 0.25) {
            self.searchBar.setShowsCancelButton(true, animated: true)
            self.searchBar.snp.remakeConstraints { make in
                make.left.right.equalToSuperview()
                make.height.equalTo(ContactTabBaseUI.SearchCellHeight)
                make.top.equalToSuperview().offset(SAFE_AREA_INSETS.top)
            }
            self.tableView.snp.remakeConstraints { make in
                make.left.right.equalToSuperview()
                make.top.equalToSuperview().offset(SAFE_AREA_INSETS.top)
                make.bottom.equalToSuperview().inset(self.listViewBottomInset)
            }
            self.searchBar.alpha = 1.0
            self.resultView?.isHidden = false
            self.view.layoutIfNeeded()
        }
    }

    @objc func endSearch() {
        guard let navigationBar else {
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
                make.left.right.equalToSuperview()
                make.top.equalTo(navigationBar.snp.bottom)
                make.bottom.equalToSuperview().inset(self.listViewBottomInset)
            }
            self.searchBar.alpha = 0.0
            self.resultView?.isHidden = true
            self.view.layoutIfNeeded()
        } completion: { _ in
            self.searchBar.isHidden = true
        }
    }
}
