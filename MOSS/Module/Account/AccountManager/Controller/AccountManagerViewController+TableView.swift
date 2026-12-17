//
//  AccountManagerViewController+TableView.swift
//  MOSS
//

import MossClientUI

extension AccountManagerViewController: UITableViewDelegate, UITableViewDataSource {

    /// [ [.header], [.account 1, .account 2], [.add] ]
    internal var cellTypes: [[AccountManagerCellType]] {
        var cells: [[AccountManagerCellType]] = []
        /* .account cell */
        var accountCell: [AccountManagerCellType] = []
        for _ in accounts {
            accountCell.append(.account)
        }
        // actionMode
        if actionMode == .switchAccount {
            if AccountManager.shared.needShowAccountUpdateTip() {
                // The account list page needs to show the update tip
                cells.append([.updateHeader])
            } else {
                cells.append([.header])
            }
            cells.append(accountCell)
            cells.append([.add])
        } else {
            cells.append([.editedHeader])
            cells.append(accountCell)
        }
        return cells
    }

    func numberOfSections(in tableView: UITableView) -> Int {
        return cellTypes.count
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        let data = cellTypes[section]
        return data.count
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let type = cellTypes[indexPath.section][indexPath.row]
        return type.cellHeight(viewWidth: tableView.width)
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let loginKey = AccountServiceInstance()?.keyPair

        let type = cellTypes[indexPath.section][indexPath.row]
        let cell = tableView.dequeueReusableCell(withIdentifier: type.cellIdentifier, for: indexPath)
        if let accountCell = cell as? AccountManagerCell {
            let account = accounts[indexPath.row]
            accountCell.bind(
                with: AccountManagerCell.CellData(
                    account: account,
                    isActive: account.keyPair?.npub == loginKey?.npub,
                    isEditing: actionMode == .manage
                )
            )
            accountCell.delegate = self
        }
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        // actionMode
        // In manage mode, do not respond to tap events
        if actionMode == .manage {
            return
        }
        let type = cellTypes[indexPath.section][indexPath.row]
        didSelectCell(type: type, indexRow: indexPath.row)
    }
}

extension AccountManagerViewController: AccountManagerCellDelegate {
    /// Returns to switch-account mode after removing an account
    func didClearAccount(pubkeyHex: String) {
        AccountManager.shared.removeAccount(pubkey: pubkeyHex)
        actionMode = .switchAccount
    }
}
