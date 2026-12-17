//
//  ContactProfileButtonCell.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

class ContactProfileButtonCell: BaseTableViewCell, ContactProfileCellProtocol {

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        normalColor = .bgColorContainer
        highlightedColor = .bgColorContainerActive
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    var cellType: ContactProfileCellType? {
        get {
            return buttonType
        }
        set {
            buttonType = newValue ?? .add
        }
    }

    private var buttonType: ContactProfileCellType = .add {
        didSet {
            switch buttonType {
            case .add:
                titleLabel.text = "user_profile_add_button".localized
            case .waiting:
                titleLabel.text = "user_profile_waiting_for_confirm_button".localized
            case .confirm:
                titleLabel.text = "user_profile_go_confirm".localized
            case .message:
                titleLabel.text = "user_profile_messages_button".localized
            case .call:
                titleLabel.text = "user_profile_messages_calls_button".localized
            default:
                break
            }
            buttonEnabled = buttonType != .waiting
        }
    }
    var buttonEnabled: Bool = true {
        didSet {
            if buttonEnabled {
                titleLabel.textColor = .textColorSecondary
            } else {
                titleLabel.textColor = .textColorDisabled
            }
        }
    }
    
    // MARK: UI
    override func setupSubviews() {
        contentView.addSubview(titleLabel)
    }
    
    override func buildConstraints() {
        titleLabel.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
    }

    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleMedium)
        label.textColor = .textColorSecondary
        return label
    }()
}
