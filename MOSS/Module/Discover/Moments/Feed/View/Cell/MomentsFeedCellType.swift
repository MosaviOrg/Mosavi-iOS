//
//  MomentsFeedCellType.swift
//  MOSS
//

import MossKit

enum MomentsFeedCellType: CaseIterable {
    case base
    case header
    case post
    case emptyData
    case invalidData
    case banner

    var cellClass: MomentsFeedBaseCell.Type {
        switch self {
        case .base:
            return MomentsFeedBaseCell.self
        case .header:
            return MomentsFeedHeaderCell.self
        case .post:
            return MomentsFeedPostCell.self
        case .emptyData:
            return MomentsFeedEmptyDataCell.self
        case .invalidData:
            return MomentsFeedInvalidDataCell.self
        case .banner:
            return MomentsFeedBannerCell.self
        }
    }

    var cellIdentifier: String {
        return cellClass.cellIdentifier
    }
}
