//
//  SettingsAboutViewController+Table.swift
//  MOSS
//

import MossClientUI

extension SettingsAboutViewController: UITableViewDelegate, UITableViewDataSource {
    func numberOfSections(in tableView: UITableView) -> Int {
        return cellTypes.count
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return cellTypes[section].count
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let type = cellTypes[indexPath.section][indexPath.row]
        return type.cellHeight
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let type = cellTypes[indexPath.section][indexPath.row]
        let cell = tableView.dequeueReusableCell(withIdentifier: type.cellIdentifier, for: indexPath)

        if let item = cell as? SettingsAboutCell {
            item.cellType = type
        }
        if let item = cell as? SettingsAboutVersionCell {
            item.hasNewVersion = hasNewVersion
        }
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let type = cellTypes[indexPath.section][indexPath.row]
        didSelectCell(type: type, indexRow: indexPath.row)
    }
}
