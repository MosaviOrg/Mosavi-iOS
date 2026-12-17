//
//  ForwardSendGroupShareCell.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import MossKit
import SnapKit
import MossNostrKit

class ForwardSendGroupShareCell: BaseTableViewCell, ChatForwardSendCellProtocol {
    static let cardHeight: CGFloat = 68.0
    static let cardWidth: CGFloat = 172.0
    static let bottomPadding: CGFloat = 4
    static var cellHeight: CGFloat {
        return cardHeight + bottomPadding
    }

    func bind(sharedData: ForwardSharedData?) {
        guard case let .groupShare(groupCard) = sharedData?.firstItem,
              let pubkey = groupCard.sharedPubkey else {
            return
        }
        groupAvatarView.groupAvatarURL = groupCard.picture
        let metadata = UserMetadataOpr.shared.find(pubkey: pubkey)
        var name: String = metadata?.userName ?? NostrUtils.shortenPubkey(pubkey)
        if name.count > 12 {
            name = String(name.prefix(12)) + "..."
        }
        descLabel.text = groupCard.descText(userName: name)
    }

    override func setupSubviews() {
        contentView.addSubview(cardBackView)
        cardBackView.addSubview(groupAvatarView)
        cardBackView.addSubview(titleLabel)
        cardBackView.addSubview(descLabel)
    }

    override func buildConstraints() {
        cardBackView.snp.makeConstraints { make in
            make.width.equalTo(Self.cardWidth)
            make.height.equalTo(Self.cardHeight)
            make.top.equalToSuperview()
            make.centerX.equalToSuperview()
        }
        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(8)
            make.left.equalToSuperview().offset(8)
            make.right.equalToSuperview().offset(-8)
            make.height.equalTo(12)
        }
        groupAvatarView.snp.makeConstraints { make in
            make.width.height.equalTo(34)
            make.left.equalToSuperview().offset(8)
            make.bottom.equalToSuperview().offset(-8)
        }
        descLabel.snp.makeConstraints { make in
            make.left.equalTo(groupAvatarView.snp.right).offset(6)
            make.right.equalToSuperview().offset(-8)
            make.top.equalTo(groupAvatarView).offset(-3)
        }
    }

    lazy var cardBackView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 4.0
        view.backgroundColor = .bgColorContainer
        return view
    }()

    lazy var groupAvatarView: AvatarView = {
        return AvatarView()
    }()

    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .bodySmall)
        label.textColor = .textColorPrimary
        label.textAlignment = .left
        label.numberOfLines = 1
        label.text = "message_tag_group_card".localized
        return label
    }()

    lazy var descLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .bodyExtraSmall)
        label.textColor = .textColorCardtext
        label.textAlignment = .left
        label.numberOfLines = 3
        return label
    }()
}
