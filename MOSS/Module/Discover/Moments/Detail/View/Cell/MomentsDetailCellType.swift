//
//  MomentsDetailCellType.swift
//  MOSS
//

import MossClientUI

enum MomentsDetailCellType: CaseIterable {
    case info
    case content
    case action
    case likes
    case reply

    var cellClass: BaseTableViewCell.Type {
        switch self {
        case .info:
            return MomentsDetailInfoCell.self
        case .content:
            return MomentsDetailContentCell.self
        case .action:
            return MomentsDetailActionCell.self
        case .likes:
            return MomentsDetailLikesCell.self
        case .reply:
            return MomentsDetailReplyCell.self
        }
    }

    var cellIdentifier: String {
        return cellClass.cellIdentifier
    }
}
