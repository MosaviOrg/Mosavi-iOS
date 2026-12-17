//
//  SearchRootResultView+Delegate.swift
//  MOSS
//

import Foundation
import MossNostrKit

extension SearchRootResultView: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return data.count
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let cellType = data.value(of: indexPath.row)
        return cellType?.cellHeight ?? 0
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cellType = data.value(of: indexPath.row) else {
            return UITableViewCell()
        }
        let cell = tableView.dequeueReusableCell(withIdentifier: cellType.cellIdentifier, for: indexPath)
        if let titleCell = cell as? SearchResultTitleCell {
            titleCell.cellType = cellType
        } else if let moreCell = cell as? SearchResultMoreCell {
            moreCell.cellType = cellType
        } else if let pubkeyCell = cell as? SearchResultPubkeyCell {
            pubkeyCell.pubkey = searchText
            pubkeyCell.updateUI()
        } else if let bizCell = cell as? SearchResultBizCell {
            let baseModel = searchBaseModel(for: indexPath)
            bizCell.baseModel = baseModel
            bizCell.isLastCell = isLastBizCell(with: indexPath)
            bizCell.updateUI()
        }
        return cell
    }

    /// Determines whether this is the last row of SearchResultBizCell
    func isLastBizCell(with indexPath: IndexPath) -> Bool {
        // Whether the indexPath of the next row is a SearchResultBizCell
        let nextIndexPath = IndexPath(row: indexPath.row + 1, section: indexPath.section)
        let nextCellType = data.value(of: nextIndexPath.row)
        if nextCellType?.isBiz == true {
            return false
        }
        return true
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let cellType = data.value(of: indexPath.row)
        switch cellType {
        case .contact, .multiContact, .group, .multiGroup, .channel, .channelUnjoined, .multiChannel, .chat, .message:
            didSelectModel(indexPath: indexPath)
        case .contactMore:
            delegate?.searchResultView(self, didSelectMore: .contactMore)
        case .groupMore:
            delegate?.searchResultView(self, didSelectMore: .groupMore)
        case .channelJoinedMore:
            delegate?.searchResultView(self, didSelectMore: .channelJoinedMore)
        case .channelUnjoinedMore:
            delegate?.searchResultView(self, didSelectMore: .channelUnjoinedMore)
        case .chatMore:
            delegate?.searchResultView(self, didSelectMore: .chatMore)
        case .pubkey:
            if let pubkey = try? NostrUtils.parseToPubkey(searchText) {
                ContactServiceInstance()?.pushContactProfile(with: pubkey)
            }
        default:
            break
        }
    }

    func searchBaseModel(for indexPath: IndexPath) -> SearchBaseModel? {
        if indexPath.row < numberOfModelBeforeGroup {
            // return contact model
            let modelIndex = indexPath.row - 2
            return contactModels.value(of: modelIndex)
        } else if indexPath.row < numberOfModelBeforeChannel {
            // return group model
            let modelIndex = indexPath.row - 2 - numberOfModelBeforeGroup
            return groupModels.value(of: modelIndex)
        } else if indexPath.row < numberOfModelBeforeUnjoinedChannel {
            // return joined channel model
            let modelIndex = indexPath.row - 2 - numberOfModelBeforeChannel
            return channelModels.value(of: modelIndex)
        } else if indexPath.row < numberOfModelBeforeChat {
            // return unjoined channel model
            let modelIndex = indexPath.row - 2 - numberOfModelBeforeUnjoinedChannel
            return unjoinedChannelModels.value(of: modelIndex)
        } else {
            // return chat msg model
            let modelIndex = indexPath.row - 2 - numberOfModelBeforeChat
            return chatMsgModels.value(of: modelIndex)
        }
    }
}
