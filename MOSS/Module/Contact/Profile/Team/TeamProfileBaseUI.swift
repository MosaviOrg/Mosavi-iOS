//
//  TeamProfileBaseUI.swift
//  MOSS
//

import MossClientUI
import MossClientDB

protocol TeamProfileCellProtocol {
    var cellType: TeamProfileCellType { get set }

    func updateUI(with teamEntity: ServerMetadataEntity?)
}

enum TeamProfileCellType: CaseIterable {
    case info
    case about
    case separator
    case message

    var cellClass: BaseTableViewCell.Type {
        switch self {
        case .info:
            return TeamProfileInfoCell.self
        case .about:
            return TeamProfileAboutCell.self
        case .separator:
            return ProfileSeparatorCell.self
        case .message:
            return TeamProfileButtonCell.self
        }
    }

    var cellIdentifier: String {
        return cellClass.cellIdentifier
    }

    var cellHeight: CGFloat {
        switch self {
        case .info:
            return TeamProfileBaseUI.Cell.Info
        case .about:
            return TeamProfileBaseUI.Cell.About
        case .separator:
            return TeamProfileBaseUI.Cell.Separator
        case .message:
            return TeamProfileBaseUI.Cell.Button
        }
    }
}

struct TeamProfileBaseUI {
    struct Cell {
        static let Info = 96.0
        static let About = 54.0
        static let Separator = 8.0
        static let Button = 54.0

        static let LRPadding = 16.0
    }

    struct Info {
        static let AvatarWH = 80.0
    }

    struct About {
        static let TitleWidth = 80.0
    }
}
