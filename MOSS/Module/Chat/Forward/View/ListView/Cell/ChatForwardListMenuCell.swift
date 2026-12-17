//
//  ChatForwardListMenuCell.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

extension ChatForwardCellType {
    var menuImage: UIImage? {
        switch self {
        case .contact:
            return .contactSelect
        case .group:
            return .contactGroupChat
        case .channel:
            return .contactChannel
        default:
            return nil
        }
    }

    var menuTitle: String? {
        switch self {
        case .contact:
            return "se_select_chats_menu_select_from_contacts".localized
        case .group:
            return "se_select_chats_menu_select_group_chats".localized
        case .channel:
            return "se_select_chats_menu_select_channel_chats".localized
        default:
            return nil
        }
    }
}

class ChatForwardListMenuCell: BaseTableViewCell {

    var cellType: ChatForwardCellType? {
        didSet {
            leftIcon.image = cellType?.menuImage
            label.text = cellType?.menuTitle
        }
    }

    // MARK: - UI

    override func setupSubviews() {
        normalColor = .bgColorContainer
        highlightedColor = .bgColorContainerActive
        contentView.addSubview(leftIcon)
        contentView.addSubview(label)
    }

    override func buildConstraints() {
        leftIcon.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(16.0)
            make.width.height.equalTo(38.0)
            make.centerY.equalToSuperview()
        }

        label.snp.makeConstraints { make in
            make.left.equalTo(leftIcon.snp.right).offset(16.0)
            make.centerY.equalToSuperview()
        }
    }

    // MARK: UI
    lazy var leftIcon: UIImageView = {
        let leftIcon = UIImageView(image: .contactSelect)
        leftIcon.translatesAutoresizingMaskIntoConstraints = false
        return leftIcon
    }()

    lazy var label: UILabel = {
        let label = UILabel()
        label.text = "Select from Contacts"
        label.font = UIFont.pingFangMedium(ofSize: .titleMedium)
        return label
    }()
}
