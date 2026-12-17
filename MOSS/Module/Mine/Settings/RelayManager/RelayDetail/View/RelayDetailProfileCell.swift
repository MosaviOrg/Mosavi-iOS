//
//  RelayDetailProfileCell.swift
//  MOSS
//

import MossClientNet
import UIKit
import SnapKit
import SDWebImage

class RelayDetailProfileCell: UITableViewCell {
    static let cellIdentifier = RelayDetailProfileCell.self.description()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.backgroundColor = .bgColorContainer
        selectionStyle = .none
        setupSubviews()
        buildConstraints()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    var avatarURL: URL? {
        didSet {
            avatarImageView.sd_setImage(with: avatarURL, placeholderImage: .defaultAvatar)
        }
    }
    
    var userName: String? {
        didSet {
            nameLabel.text = userName
        }
    }
    
    // MARK: UI
    private func setupSubviews() {
        contentView.addSubview(avatarImageView)
        contentView.addSubview(nameLabel)
        contentView.addSubview(separatorLine)
    }
    
    private func buildConstraints() {
        avatarImageView.snp.makeConstraints { make in
            make.height.width.equalTo(RelayDetailBaseUI.avatarWH)
            make.left.equalToSuperview().offset(RelayDetailBaseUI.contentLROffset)
            make.top.equalToSuperview().offset(8)
            make.bottom.equalToSuperview().inset(8)
        }
        nameLabel.snp.makeConstraints { make in
            make.left.equalTo(avatarImageView.snp.right).offset(8)
            make.centerY.equalTo(avatarImageView)
        }
        separatorLine.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(RelayDetailBaseUI.contentLROffset)
            make.bottom.right.equalToSuperview()
            make.height.equalTo(UIDevice.onePixel)
        }
    }
    
    lazy var avatarImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.layer.cornerRadius = 8.0
        imageView.layer.masksToBounds = true
        return imageView
    }()
    lazy var nameLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleExtraLarge)
        label.textColor = .textColorSecondary
        label.numberOfLines = 0
        return label
    }()
    lazy var separatorLine: UIView = {
        let view = UIView()
        view.backgroundColor = .componentStroke
        return view
    }()
}
