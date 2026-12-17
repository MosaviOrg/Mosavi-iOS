//
//  MomentsMessageViewController+TableView.swift
//  MOSS
//

import MossClientUI
import MossKit

extension MomentsMessageViewController: UITableViewDelegate, UITableViewDataSource {
    var sectionTypes: [MomentsMessageCellType] {
        if config.type == .new {
            return [.message, .allMessageButton]
        }
        return [.message]
    }

    func getCellType(for indexPath: IndexPath) -> MomentsMessageCellType {
        let type = sectionTypes[indexPath.section]
        switch type {
        case .allMessageButton:
            return .allMessageButton
        default:
            break
        }
        let model = messageList.value(of: indexPath.row)
        if model is MomentsMessageLikesModel {
            return .likesMessage
        } else if model is MomentsMessageReplyModel {
            return .replyMessage
        }
        return .message
    }

    func numberOfSections(in tableView: UITableView) -> Int {
        return sectionTypes.count
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        let type = sectionTypes[section]
        switch type {
        case .message:
            return messageList.count
        case .allMessageButton:
            return 1
        default:
            return 0
        }
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let type = sectionTypes[indexPath.section]
        switch type {
        case .message:
            if let model = messageList.value(of: indexPath.row) {
                return model.cellHeight
            }
            return 0
        case .allMessageButton:
            return MomentsMessageAllButtonCell.cellHeight
        default:
            return 0
        }
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cellType = getCellType(for: indexPath)
        let cell = tableView.dequeueReusableCell(withIdentifier: cellType.cellIdentifier, for: indexPath)

        if let cell = cell as? MomentsMessageLikesCell, let model = messageList.value(of: indexPath.row) as? MomentsMessageLikesModel {
            cell.updateUI(with: model)
            return cell
        }
        if let cell = cell as? MomentsMessageReplyCell, let model = messageList.value(of: indexPath.row) as? MomentsMessageReplyModel {
            cell.updateUI(with: model)
            return cell
        }
        if let cell = cell as? MomentsMessageAllButtonCell {
            cell.onAllLabelTapped = { [weak self] in
                self?.pushToAllMessagesViewController()
            }
        }

        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let type = sectionTypes[indexPath.section]
        if type != .message {
            return
        }
        // Navigate to the detail page
        if let model = messageList.value(of: indexPath.row) {
            let detailVC = MomentsDetailViewController(config: .init(postID: model.postID))
            navigationController?.pushViewController(detailVC, animated: true)
        }
    }

    func pushToAllMessagesViewController() {
        // Navigate to the all-messages page
        let messageVC = MomentsMessageViewController(config: .init(type: .all))
        navigationController?.pushViewController(messageVC, animated: true)
    }
}
