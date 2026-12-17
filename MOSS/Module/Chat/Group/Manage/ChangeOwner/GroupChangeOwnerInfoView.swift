//
//  GroupChangeOwnerInfoView.swift
//  MOSS
//

import MossClientUI
import MossClientNet
import MossClientDB
import SnapKit
import MossKit

class GroupChangeOwnerInfoView: BaseView {

    func updateUI(
        groupMetadata: GroupMetadataEntity?,
        selfMemberEntity: GroupMemberEntity?,
        info: GroupChangeOwnerInfo?
    ) {
        guard let groupMetadata, let selfMemberEntity, let info else {
            return
        }
        let groupId = groupMetadata.id
        if selfMemberEntity.role == .owner {
            // I am the owner, show the invitee info
            let targetPubkey = info.targetPubkey
            let avatarURL = UserMetadataOpr.shared.findAvatarUrl(pubkey: targetPubkey)
            avatarView.avatarURL = avatarURL
            let name = GroupMemberOpr.shared.findGroupUserName(groupId: groupId, pubkey: targetPubkey)
            nameLabel.text = name
        } else {
            // I am not the owner, show the group info
            let avatarURL = groupMetadata.avatarURL
            avatarView.groupAvatarURL = avatarURL
            nameLabel.text = GroupDisplayUtils.chatNavigationTitle(groupId: groupId, groupEntity: groupMetadata)
            statusLabel.text = nil
        }

        let expiredAt = TimeInterval(info.expiredAt) / 1000.0
        let date = Date(timeIntervalSince1970: expiredAt)
        let dateString = TimeTextFormatter.normalSecondTimeText(time: date)
        infoLabel.text = "group_transfer_ownership_page_invite_pending_expiry_text".localizedFormat(dateString)
    }

    override func setupSubviews() {
        addSubview(topLine)
        addSubview(avatarView)
        addSubview(labelStackView)
        labelStackView.addArrangedSubview(nameLabel)
        labelStackView.addArrangedSubview(statusLabel)
        addSubview(bottomLine)
        addSubview(infoLabel)
    }

    override func buildConstraints() {
        topLine.snp.makeConstraints { make in
            make.top.left.right.equalToSuperview()
            make.height.equalTo(1)
        }
        avatarView.snp.makeConstraints { make in
            make.top.equalTo(topLine.snp.bottom).offset(6)
            make.left.equalToSuperview().offset(18)
            make.width.height.equalTo(38)
        }
        labelStackView.snp.makeConstraints { make in
            make.centerY.equalTo(avatarView)
            make.left.equalTo(avatarView.snp.right).offset(16)
            make.right.equalToSuperview().offset(-18)
        }
        bottomLine.snp.makeConstraints { make in
            make.top.equalTo(avatarView.snp.bottom).offset(6)
            make.left.right.equalToSuperview()
            make.height.equalTo(1)
        }
        infoLabel.snp.makeConstraints { make in
            make.left.right.equalToSuperview().inset(18)
            make.top.equalTo(bottomLine.snp.bottom).offset(8)
            make.bottom.equalToSuperview()
        }
    }

    lazy var topLine: UIView = {
        let view = UIView()
        view.backgroundColor = .componentStroke
        return view
    }()

    lazy var avatarView: AvatarView = {
        let view = AvatarView()
        return view
    }()

    lazy var labelStackView: UIStackView = {
        let sv = UIStackView()
        sv.axis = .vertical
        sv.spacing = 2
        sv.alignment = .leading
        return sv
    }()

    lazy var nameLabel: UILabel = {
        let label = UILabel()
        label.textColor = .textColorSecondary
        label.font = .pingFangSemibold(ofSize: .titleMedium)
        label.textAlignment = .left
        return label
    }()

    lazy var statusLabel: UILabel = {
        let label = UILabel()
        label.textColor = .textColorMoments
        label.font = .pingFangRegular(ofSize: .bodyMedium)
        label.textAlignment = .left
        label.text = "group_transfer_ownership_menu_status_awaiting_recipient_confirmation".localized
        return label
    }()

    lazy var bottomLine: UIView = {
        let view = UIView()
        view.backgroundColor = .componentStroke
        return view
    }()

    lazy var infoLabel: UILabel = {
        let label = UILabel()
        label.textColor = .textColorPlaceholder
        label.font = .pingFangRegular(ofSize: .bodyMedium)
        label.textAlignment = .left
        label.numberOfLines = 0
        return label
    }()
}
