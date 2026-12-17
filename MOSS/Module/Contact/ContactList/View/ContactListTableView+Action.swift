//
//  ContactListTableView+Action.swift
//  MOSS
//

import UIKit

extension ContactListTableView {
    func didSelectCell(indexPath: IndexPath) {
        if handleSelectedSearch(indexPath: indexPath) {
            return
        }
        if handleSelectedNormalCell(indexPath: indexPath) {
            return
        }
        if handleSelectedMultiCell(indexPath: indexPath) {
            return
        }
    }

    private func handleSelectedSearch(indexPath: IndexPath) -> Bool {
        guard sectionType(section: indexPath.section) == .function,
              fixedCellTypes[indexPath.row] == .search else {
            return false
        }
        listDelegate?.didSelectedSearch()
        return true
    }

    private func handleSelectedNormalCell(indexPath: IndexPath) -> Bool {
        let cell = self.cellForRow(at: indexPath)
        guard let userCell = cell as? ContactTabUserCell,
              let entity = userCell.contactEntity else {
            return false
        }
        listDelegate?.didSelectedContact(contact: entity)
        return true
    }

    private func handleSelectedMultiCell(indexPath: IndexPath) -> Bool {
        guard let cell = self.cellForRow(at: indexPath),
              let multiCell = cell as? ContactTabMultiSelectUserCell,
              let entity = multiCell.contactEntity else {
            return false
        }
        if listDelegate?.canSelectMultiContact(contact: entity) == true {
            multiCell.didSelectedCell()
            listDelegate?.didSelectedContact(contact: entity)
            return true
        }
        return false
    }
}
