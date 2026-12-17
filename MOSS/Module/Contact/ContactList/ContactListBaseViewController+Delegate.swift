//
//  ContactListBaseViewController+Delegate.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import MossKit

extension ContactListBaseViewController: ContactServicePresentResult {
    func refreshContact() {
        tableView.refreshContactList()
        resultView?.search(text: searchBar.text)
    }
}

extension ContactListBaseViewController: MossSearchBarDelegate {
    func searchBarCancelButtonClicked(_ searchBar: MossSearchBar) {
        resultView?.search(text: nil)
        endSearch()
    }

    func searchBar(_ searchBar: MossSearchBar, textDidChange searchText: String) {
        resultView?.search(text: searchBar.text)
    }

    func searchBarSearchButtonClicked(_ searchBar: MossSearchBar) {
        resultView?.search(text: searchBar.text)
        searchBar.resignFirstResponder()
    }
}

extension ContactListBaseViewController: ContactListTableViewDelegate {
    func didSelectedSearch() {
        beginSearch()
    }

    func didSelectedContact(contact: ContactEntity) {
        listSelectedContact(pubkey: contact.pubkey)
    }

    func prepardMultiContactIsSelected(contact: ContactEntity) -> Bool {
        return config.prepareContactSelect?(contact.pubkey) ?? false
    }

    func canSelectMultiContact(contact: ContactEntity) -> Bool {
        return config.checkContactSelect?(contact.pubkey) ?? true
    }
}
