//
//  ChatForwardSendTableView+Delegate.swift
//  MOSS
//

extension ChatForwardSendTableView: UITableViewDelegate, UITableViewDataSource {

    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let isAtTop = scrollView.contentOffset.y <= 0
        let isAtBottom = scrollView.contentOffset.y >= max(0, scrollView.contentSize.height - scrollView.bounds.height)

        topMaskView.isHidden = isAtTop
        bottomMaskView.isHidden = isAtBottom
    }

    func numberOfSections(in tableView: UITableView) -> Int {
        return sectionType.count
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        let type = sectionType[section]
        switch type {
        case .chat:
            return chatModels.count
        default:
            return 1
        }
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let type = sectionType[indexPath.section]
        let cell = tableView.dequeueReusableCell(withIdentifier: type.cellIdentifier, for: indexPath)
        if let sendCell = cell as? ChatForwardSendCellProtocol {
            sendCell.bind(sharedData: sharedData)
            switch type {
            case .chat:
                let chatModel = chatModels.value(of: indexPath.row)
                sendCell.bind(chatModel: chatModel)
                let isLast = indexPath.row == chatModels.count - 1
                sendCell.showSeparatorLine(!isLast)
            default:
                break
            }
        }
        return cell
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let type = sectionType[indexPath.section]
        return type.cellHeight(sharedData: sharedData)
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let type = sectionType[indexPath.section]
        switch type {
        case .chat:
            guard let chatModel = chatModels.value(of: indexPath.row) else {
                return
            }
            ChatILog("Chat Forward send selected: \(chatModel.chatId)")
        default:
            break
        }
    }
}
