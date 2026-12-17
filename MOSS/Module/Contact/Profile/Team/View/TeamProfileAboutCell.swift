//
//  TeamProfileAboutCell.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import SnapKit
import MossKit

class TeamProfileAboutCell: BaseTableViewCell, TeamProfileCellProtocol {

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.backgroundColor = .bgColorContainer
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    var cellType: TeamProfileCellType = .about

    func updateUI(with teamEntity: ServerMetadataEntity?) {
        descLabel.text = teamEntity?.desc
    }

    // MARK: UI

    override func setupSubviews() {
        contentView.addSubview(titleLabel)
        contentView.addSubview(descLabel)
    }

    override func buildConstraints() {
        titleLabel.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(TeamProfileBaseUI.Cell.LRPadding)
            make.width.equalTo(TeamProfileBaseUI.About.TitleWidth)
            make.centerY.equalToSuperview()
        }
        descLabel.snp.makeConstraints { make in
            make.left.equalTo(titleLabel.snp.right).offset(8.0)
            make.right.equalToSuperview()
            make.centerY.equalToSuperview()
        }
    }

    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleMedium)
        label.textColor = .textColorSecondary
        label.text = "official_team_info_about_title".localized
        label.numberOfLines = 2
        label.lineBreakMode = .byCharWrapping
        label.setContentCompressionResistancePriority(.required, for: .horizontal)
        return label
    }()

    lazy var descLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .titleMedium)
        label.textColor = .textColorPlaceholder
        label.textAlignment = .left
        label.numberOfLines = 2
        label.text = "official_team_info_about_content".localized
        return label
    }()

}
