//
//  MineTabSettingsCell.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

class MineTabSettingsCell: BaseTableViewCell {

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        normalColor = .bgColorContainer
        highlightedColor = .bgColorContainerActive
        setupSubviews()
        buildConstraints()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    var cellType: MineTabCellType = .settings {
        didSet {
            leftIcon.image = cellType.cellLeftIcon
            titleLabel.text = cellType.cellTitle
        }
    }

    override func setupSubviews() {
        contentView.addSubview(leftIcon)
        contentView.addSubview(titleLabel)
        contentView.addSubview(rightArrow)
    }

    override func buildConstraints() {
        leftIcon.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(MineTabBaseUI.contentLROffset)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(24)
        }
        titleLabel.snp.makeConstraints { make in
            make.left.equalTo(leftIcon.snp.right).offset(MineTabBaseUI.contentLROffset)
            make.centerY.equalToSuperview()
        }
        rightArrow.snp.makeConstraints { make in
            make.right.equalToSuperview().inset(MineTabBaseUI.contentLROffset)
            make.width.height.equalTo(MineTabBaseUI.iconWH)
            make.centerY.equalToSuperview()
        }
    }

    // MARK: Subview
    lazy var leftIcon: UIImageView = {
        return UIImageView(image: .minetabSettings24)
    }()

    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .markLarge)
        label.textColor = .textColorSecondary
        label.setContentCompressionResistancePriority(.required, for: .horizontal)
        return label
    }()

    lazy var rightArrow: UIImageView = {
        return UIImageView(image: .rightArrow24)
    }()
}

extension MineTabSettingsCell: MineTabCellAction {
    func didSelectCell() {
        switch cellType {
        case .settings:
            let settingsVC = SettingsViewController()
            self.navigationController()?.pushViewController(settingsVC, animated: true)
        case .feedback:
            if let feedbackVC = SettingsFeedbackViewController() {
                let navController = UINavigationController(rootViewController: feedbackVC)
                navController.modalPresentationStyle = .fullScreen
                self.navigationController()?.present(navController, animated: true)
            }
        default:
            break
        }
    }
}
