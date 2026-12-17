//
//  ChatMessageGroupCardCell.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

class ChatMessageGroupCardCell: ChatMessageBaseCell {
    var groupCardModel: MessageGroupCardModel? {
        return cellModel as? MessageGroupCardModel
    }

    override func updateUI() {
        super.updateUI()
        guard let groupCardModel else {
            return
        }
        groupAvatarView.groupAvatarURL = groupCardModel.groupAvatarURL
        titleLabel.text = "message_tag_group_card".localized
        if var name: String = groupCardModel.groupSharedUserName {
            if name.count > 12 {
                name = String(name.prefix(12)) + "..."
            }
            descLabel.text = groupCardModel.card?.descText(userName: name)
        }
    }

    // MARK: UI
    override func setupSubviews() {
        super.setupSubviews()
        containerView.addSubview(cardBackView)
        cardBackView.addSubview(cardContentView)
        cardContentView.addSubview(groupAvatarView)
        cardContentView.addSubview(titleLabel)
        cardContentView.addSubview(descLabel)
    }

    override func buildConstraints() {
        super.buildConstraints()
        cardBackView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        cardContentView.snp.makeConstraints { make in
            make.horizontalEdges.equalToSuperview().inset(MessageCellBaseUI.Group.lrOffset)
            make.verticalEdges.equalToSuperview().inset(MessageCellBaseUI.Group.tbOffset)
        }
        titleLabel.snp.makeConstraints { make in
            make.top.left.right.equalToSuperview()
        }
        groupAvatarView.snp.makeConstraints { make in
            make.width.height.equalTo(MessageCellBaseUI.Group.avatarWH)
            make.left.bottom.equalToSuperview()
        }
        descLabel.snp.makeConstraints { make in
            make.top.equalTo(groupAvatarView).offset(-3)
            make.left.equalTo(groupAvatarView.snp.right).offset(MessageCellBaseUI.Group.offset)
            make.right.equalToSuperview()
        }
    }

    lazy var cardBackView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 4.0
        view.backgroundColor = .bgColorContainer
        return view
    }()

    lazy var cardContentView: UIView = {
        return UIView()
    }()

    lazy var groupAvatarView: AvatarView = {
        return AvatarView()
    }()

    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleSmall)
        label.textColor = .textColorPrimary
        label.textAlignment = .left
        label.numberOfLines = 1
        label.text = "message_tag_group_card".localized
        return label
    }()

    lazy var descLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .bodySmall)
        label.textColor = .textColorCardtext
        label.textAlignment = .left
        label.numberOfLines = 3
        return label
    }()
}
