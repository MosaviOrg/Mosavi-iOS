//
//  MomentsFeedReplyCellType.swift
//  MOSS
//

import MossClientUI
import MossKit

enum MomentsFeedReplyCellType: CaseIterable {
    case reply
    case showMore

    var cellClass: BaseTableViewCell.Type {
        switch self {
        case .reply:
            return MomentsFeedReplyCell.self
        case .showMore:
            return MomentsFeedReplyShowMoreCell.self
        }
    }

    var cellIdentifier: String {
        return cellClass.cellIdentifier
    }
}
