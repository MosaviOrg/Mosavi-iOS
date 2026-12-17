//
//  ChatBurnAfterReadSettingsViewController+Table.swift
//  MOSS
//

import MossClientUI

extension ChatBurnAfterReadSettingsViewController: UITableViewDataSource, UITableViewDelegate {
    var cellData: [ChatBurnAfterReadSettingsCellType] {
        var result: [ChatBurnAfterReadSettingsCellType] = []
        result.append(.fourWeeks)
        result.append(.oneWeek)
        result.append(.oneDay)
        result.append(.eightHours)
        result.append(.oneHour)
        result.append(.fiveMinutes)
        result.append(.customTime)

        return result
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return cellData.count
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let cellType = cellData[indexPath.row]
        return cellType.cellHeight
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cellType = cellData[indexPath.row]
        let cell = tableView.dequeueReusableCell(withIdentifier: cellType.cellIdentifier, for: indexPath)

        if let cell = cell as? ChatBurnAfterReadSettingsPresetCell {
            cell.cellType = cellType
            cell.configure(ttlContent: selectedTTLContent)
        } else if let cell = cell as? ChatBurnAfterReadSettingsCustomCell {
            cell.cellType = cellType
            cell.configure(ttlContent: selectedTTLContent)
        }
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let cellType = cellData[indexPath.row]
        tableCellSelected(cellType)
    }
}
