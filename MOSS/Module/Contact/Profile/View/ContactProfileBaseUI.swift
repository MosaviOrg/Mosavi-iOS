//
//  ContactProfileBaseUI.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import Foundation

protocol ContactProfileCellProtocol {
    var cellType: ContactProfileCellType? { get set }
    static func calculateCellHeight(applyEntity: ContactApplyEntity,
                                    userEntity: UserMetadataEntity?) -> CGFloat
    func updateUI(with userEntity: UserMetadataEntity)
    func updateUI(with applyEntity: ContactApplyEntity)
}
extension ContactProfileCellProtocol {
    static func calculateCellHeight(applyEntity: ContactApplyEntity,
                                    userEntity: UserMetadataEntity?) -> CGFloat {
        return 0.0
    }
    func updateUI(with userEntity: UserMetadataEntity) {}
    func updateUI(with applyEntity: ContactApplyEntity) {}
}

enum ContactProfileCellType: CaseIterable {
    case user
    case pubkey
    case desc
    case reply
    case separator
    case add
    case waiting
    case confirm
    case message
    case call
    case blockFromMe
    case moments

    var cellClass: BaseTableViewCell.Type {
        switch self {
        case .user:
            return ContactProfileUserCell.self
        case .pubkey:
            return ContactProfilePubkeyCell.self
        case .desc:
            return ContactProfileDescCell.self
        case .reply:
            return ContactProfileReplyCell.self
        case .separator:
            return ProfileSeparatorCell.self
        case .add, .waiting, .confirm, .message, .call:
            return ContactProfileButtonCell.self
        case .blockFromMe:
            return ContactProfileBlockCell.self
        case .moments:
            return ContactProfileMomentsCell.self
        }
    }
    
    var cellIdentifier: String {
        return cellClass.cellIdentifier
    }

    var cellHeight: CGFloat {
        switch self {
        case .user:
            return ContactProfileBaseUI.UserCellHeight
        case .reply, .desc:
            return UITableView.automaticDimension
        case .separator:
            return ContactProfileBaseUI.SeparatorHeight
        case .pubkey, .add, .waiting, .confirm, .message, .call:
            return ContactProfileBaseUI.ButtonCellHeight
        case .blockFromMe:
            return ContactProfileBaseUI.BlockCellHeight
        case .moments:
            return ContactProfileBaseUI.Moments.cellHeight
        }
    }
}

struct ContactProfileBaseUI {
    static let UserCellHeight = 96.0
    static let ReplyCellHeight = 88.0
    static let SeparatorHeight = 8.0
    static let ButtonCellHeight = 54.0
    static let BlockCellHeight = 48.0

    static let contentLROffset = 16.0
    /// Left content width
    static let leftContentWidth = 80.0
    static let leftContentPaddingR = 4.0

    static let avatarWH = leftContentWidth
    static let genderWH = 24.0
    static let copyIconWH = 44.0
    static let descTBOffset = 15.0
    static let descTextLineHeight = 24.0

    static let arrowIconWH = 24.0
    static let arrowPaddingL = 4.0

    static let replyTBOffset = 10.0
    static let replyButtonHeight = 22.0
    static let replyTextLineHeight = 20.0
    static let replyTextHeight = 200.0

    struct Moments {
        static let cellHeight = 74.0
        static let previewWH = 46.0
    }
}
