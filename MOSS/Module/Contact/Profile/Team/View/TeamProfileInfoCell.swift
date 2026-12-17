//
//  TeamProfileInfoCell.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import SnapKit
import SDWebImage
import MossKit

class TeamProfileInfoCell: BaseTableViewCell, TeamProfileCellProtocol {

    var avatarClickBlock: ((UIImage) -> Void)?

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.backgroundColor = .bgColorContainer
    }

    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    @objc private func avatarButtonAction() {
        avatarClickBlock?(avatarImageView.image ?? .appTeam)
    }

    var cellType: TeamProfileCellType = .info

    func updateUI(with teamEntity: ServerMetadataEntity?) {
        avatarImageView.sd_setImage(with: teamEntity?.avatarURL, placeholderImage: .appTeam)
        nameLabel.text = teamEntity?.name
        if let nameColor = teamEntity?.nameColor {
            nameLabel.textColor = UIColor.color(hexString: nameColor)
        }
    }

    // MARK: - UI

    override func setupSubviews() {
        contentView.addSubview(avatarImageView)
        contentView.addSubview(avatarButton)
        contentView.addSubview(nameLabel)
    }

    override func buildConstraints() {
        avatarImageView.snp.makeConstraints { make in
            make.height.width.equalTo(TeamProfileBaseUI.Info.AvatarWH)
            make.left.equalToSuperview().offset(TeamProfileBaseUI.Cell.LRPadding)
            make.centerY.equalToSuperview()
        }
        avatarButton.snp.makeConstraints { make in
            make.edges.equalTo(avatarImageView)
        }
        nameLabel.snp.makeConstraints { make in
            make.left.equalTo(avatarImageView.snp.right).offset(8.0)
            make.centerY.equalTo(avatarImageView)
            make.right.equalToSuperview()
        }
    }

    lazy var avatarImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.layer.cornerRadius = 8.0
        imageView.clipsToBounds = true
        return imageView
    }()

    lazy var avatarButton: CustomButton = {
        let button = CustomButton()
        button.backgroundColor = .clear
        button.addTarget(self, action: #selector(avatarButtonAction), for: .touchUpInside)
        return button
    }()

    lazy var nameLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleExtraLarge)
        label.textColor = .textColorSecondary
        label.text = "official_team_name".localized
        return label
    }()
}
