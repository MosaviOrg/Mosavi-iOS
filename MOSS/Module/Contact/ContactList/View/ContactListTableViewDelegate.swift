//
//  ContactListTableViewDelegate.swift
//  MOSS
//

import MossClientDB
import Foundation

protocol ContactListTableViewDelegate: AnyObject {
    func didSelectedSearch()

    func didSelectedContact(contact: ContactEntity)

    func prepardMultiContactIsSelected(contact: ContactEntity) -> Bool

    func canSelectMultiContact(contact: ContactEntity) -> Bool
}
