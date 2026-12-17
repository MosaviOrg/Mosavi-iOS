//
//  SearchChatMessageViewController+Delegate.swift
//  MOSS
//

import MossClientUI
import Foundation

extension SearchChatMessageViewController: UITableViewDataSource, UITableViewDelegate {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return data.count
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let cellType = data.value(of: indexPath.row)
        return cellType?.cellHeight ?? 0
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cellType = data.value(of: indexPath.row)
        if let cellType {
            let cell = tableView.dequeueReusableCell(withIdentifier: cellType.cellIdentifier, for: indexPath)
            if let titleCell = cell as? SearchResultTitleCell {
                titleCell.cellType = cellType
            } else if let chatInfoCell = cell as? SearchResultChatInfoCell {
                chatInfoCell.chatName = metadata?.searchName
                chatInfoCell.avatarURL = metadata?.searchAvatarURL
                chatInfoCell.updateUI()
            } else if let bizCell = cell as? SearchResultBizCell {
                let baseModel = searchBaseModel(for: indexPath)
                bizCell.baseModel = baseModel
                bizCell.isLastCell = baseModel == models.last
                bizCell.updateUI()
            }
            return cell
        }
        return UITableViewCell()
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let cellType = data.value(of: indexPath.row)
        switch cellType {
        case .chatInfo:
            let config = PushMessageConfiguration(chatId: config.chatID, allowMultipleChatPages: true)
            ChatServiceInstance()?.pushChatMessage(config: config)
        case .message:
            if let msgModel = searchBaseModel(for: indexPath) {
                let config = PushMessageConfiguration(chatId: msgModel.chatID, initMessageID: msgModel.messageID, initMessageCreatedAt: msgModel.createdAt, allowMultipleChatPages: true)
                ChatServiceInstance()?.pushChatMessage(config: config)
            }
        default:
            break
        }
    }

    private func searchBaseModel(for indexPath: IndexPath) -> SearchMessageModel? {
        let cellType = data.value(of: indexPath.row)
        guard cellType == .message else {
            return nil
        }
        // return chat msg model
        let modelIndex = indexPath.row - numberOfHeaderCell
        return models.value(of: modelIndex)
    }
}
