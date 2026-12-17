//
//  MomentsPublishCellType.swift
//  MOSS
//

import MossClientUI

enum MomentsPublishCellType: CaseIterable {
    case input      // case input      // Text input
    case image      // case image      // Image
    case video      // case video      // Video
    case add        // case add        // Add button
    case block      // case block      // Placeholder or unavailable state

    var cellClass: BaseCollectionViewCell.Type {
        switch self {
        case .input:
            return MomentsPublishInputCell.self
        case .image:
            return MomentsPublishImageCell.self
        case .video:
            return MomentsPublishVideoCell.self
        case .add:
            return MomentsPublishAddCell.self
        case .block:
            return MomentsPublishBlockCell.self
        }
    }

    var cellIdentifier: String {
        return cellClass.cellIdentifier
    }
}
