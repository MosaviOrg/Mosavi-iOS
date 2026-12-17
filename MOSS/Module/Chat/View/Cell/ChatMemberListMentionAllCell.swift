//
//  ChatMemberListMentionAllCell.swift
//  MOSS
//

import MossClientUI
import SnapKit

class ChatMemberListMentionAllCell: BaseTableViewCell {

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        normalColor = .bgColorContainer
        highlightedColor = .bgColorContainerActive
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func setupSubviews() {
        contentView.addSubview(iconImageView)
        contentView.addSubview(titleLabel)
        contentView.addSubview(separatorLine)
    }

    override func buildConstraints() {
        iconImageView.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(ChatBaseUI.Member.contentLROffset)
            make.width.height.equalTo(ChatBaseUI.Member.avatarWH)
            make.centerY.equalToSuperview()
        }
        titleLabel.snp.makeConstraints { make in
            make.left.equalTo(iconImageView.snp.right).offset(ChatBaseUI.Member.contentLROffset)
            make.right.equalToSuperview().inset(ChatBaseUI.Member.contentLROffset)
            make.centerY.equalToSuperview()
        }
        separatorLine.snp.makeConstraints { make in
            make.left.equalTo(titleLabel)
            make.bottom.right.equalToSuperview()
            make.height.equalTo(UIDevice.onePixel)
        }
    }

    lazy var iconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = .contactGroupChat
        return imageView
    }()

    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .bodyLarge)
        label.textColor = .textColorSecondary
        label.text = "group_select_mention_all_member".localized
        return label
    }()
}
