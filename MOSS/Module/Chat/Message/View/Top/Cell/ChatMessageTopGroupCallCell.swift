//
//  ChatMessageTopGroupCallCell.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

class ChatMessageTopGroupCallCell: BaseTableViewCell {

    var cellType: ChatMessageTopCellType? {
        didSet {
            updateUI()
        }
    }

    var memberPubkeys: [String]? {
        didSet {
            let count = memberPubkeys?.count ?? 0
            titleLabel.text = "\(count)" + "message_tag_group_call_member_count".localized
            memberView.members = memberPubkeys ?? []
            // The member view also hosts the join button, so the entry must be kept during the empty-room grace period.
            memberView.isHidden = false
        }
    }

    var joinGroupAction: (() -> Void)?

    private func updateUI() {
        UIView.animate(withDuration: 0.25) { [weak self] in
            guard let self = self else { return }
            if cellType == .groupCallDetail {
                arrowImageView.transform = CGAffineTransform(rotationAngle: -.pi / 2)
            } else {
                arrowImageView.transform = .identity
            }
        }
    }

    // MARK: - UI

    override func setupSubviews() {
        contentView.addSubview(containerView)
        containerView.addSubview(iconImageView)
        containerView.addSubview(titleLabel)
        containerView.addSubview(arrowImageView)
        containerView.addSubview(memberView)
    }

    override func buildConstraints() {
        containerView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(4.0)
            make.bottom.centerX.equalToSuperview()
            make.horizontalEdges.equalToSuperview().inset(ChatMessageTopBaseUI.containerLRPadding)
        }
        iconImageView.snp.makeConstraints { make in
            make.width.height.equalTo(ChatMessageTopBaseUI.iconWH)
            make.left.equalToSuperview().offset(ChatMessageTopBaseUI.iconLRPadding)
            make.top.equalToSuperview().offset(10.0)
        }
        arrowImageView.snp.makeConstraints { make in
            make.width.height.equalTo(ChatMessageTopBaseUI.iconWH)
            make.right.equalToSuperview().inset(ChatMessageTopBaseUI.iconLRPadding)
            make.centerY.equalTo(iconImageView)
        }
        titleLabel.snp.makeConstraints { make in
            make.left.equalTo(iconImageView.snp.right).offset(ChatMessageTopBaseUI.iconOffset)
            make.centerY.equalTo(iconImageView)
            make.right.equalTo(arrowImageView.snp.left).offset(-ChatMessageTopBaseUI.iconOffset)
        }
        memberView.snp.makeConstraints { make in
            make.top.equalTo(iconImageView.snp.bottom).offset(14.0)
            make.centerX.equalToSuperview()
            make.height.equalTo(ChatMessageTopBaseUI.groupCallMemberHeight)
            make.horizontalEdges.equalToSuperview().inset(6.0)
        }
    }

    lazy var containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .bgColorContainer
        view.layer.cornerRadius = 6.0
        view.layer.masksToBounds = true
        return view
    }()

    lazy var iconImageView: UIImageView = {
        return UIImageView(image: .messageTopGroupCall)
    }()

    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleSmall)
        label.textColor = .textColorCardtext
        label.numberOfLines = 1
        return label
    }()

    lazy var arrowImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = .rightArrow24
        return imageView
    }()

    lazy var memberView: ChatMessageTopGroupCallMemberView = {
        let view = ChatMessageTopGroupCallMemberView()
        view.backgroundColor = .bgColorBrandLight
        view.layer.cornerRadius = 10
        view.layer.masksToBounds = true
        view.joinButton.addActionBlock { [weak self] _ in
            self?.joinGroupAction?()
        }
        return view
    }()
}
