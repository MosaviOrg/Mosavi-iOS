//
//  TeamProfileButtonCell.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import SnapKit

class TeamProfileButtonCell: BaseTableViewCell, TeamProfileCellProtocol {

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        normalColor = .bgColorContainer
        highlightedColor = .bgColorContainerActive
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    var cellType: TeamProfileCellType = .message {
        didSet {
            switch cellType {
            case .message:
                titleLabel.text = "user_profile_messages_button".localized
            default:
                break
            }
        }
    }

    func updateUI(with teamEntity: ServerMetadataEntity?) {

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
