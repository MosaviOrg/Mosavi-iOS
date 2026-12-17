//
//  ChannelChangeOwnerInfoView.swift
//  MOSS
//

import MossClientUI
import MossClientNet
import MossClientDB
import MossKit
import SnapKit

final class ChannelChangeOwnerInfoView: BaseView {
    func updateUI(
        channelMetadata: ChannelMetadataEntity?,
        selfMemberEntity: ChannelMemberEntity?,
        info: ChannelOwnerTransferInfo?
    ) {
        guard let channelMetadata, let selfMemberEntity, let info else {
            return
        }
        let channelId = channelMetadata.id
        if selfMemberEntity.role == .owner {
            // I am the channel owner, show the invitee info
            let targetPubkey = info.targetPubkey
            let avatarURL = UserMetadataOpr.shared.findAvatarUrl(pubkey: targetPubkey)
            avatarView.avatarURL = avatarURL
            let name = ChannelMemberOpr.shared.findChannelUserName(channelId: channelId, pubkey: targetPubkey)
            nameLabel.text = name
        } else {
            // I am not the channel owner, show the channel info
            avatarView.channelAvatarURL = channelMetadata.avatarURL
            nameLabel.text = ChannelDisplayUtils.chatNavigationTitle(
                channelId: channelId,
                channelEntity: channelMetadata
            )
            statusLabel.text = nil
        }

        let expiredAt = TimeInterval(info.expiredAt) / 1000.0
        let date = Date(timeIntervalSince1970: expiredAt)
        let dateString = TimeTextFormatter.normalSecondTimeText(time: date)
        infoLabel.text = "channel_transfer_ownership_page_invite_pending_expiry_text".localizedFormat(dateString)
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

    private lazy var topLine: UIView = {
        let view = UIView()
        view.backgroundColor = .componentStroke
        return view
    }()

    private lazy var avatarView: AvatarView = {
        let view = AvatarView()
        return view
    }()

    private lazy var labelStackView: UIStackView = {
        let sv = UIStackView()
        sv.axis = .vertical
        sv.spacing = 2
        sv.alignment = .leading
        return sv
    }()

    private lazy var nameLabel: UILabel = {
        let label = UILabel()
        label.textColor = .textColorSecondary
        label.font = .pingFangSemibold(ofSize: .titleMedium)
        label.textAlignment = .left
        return label
    }()

    private lazy var statusLabel: UILabel = {
        let label = UILabel()
        label.textColor = .textColorMoments
        label.font = .pingFangRegular(ofSize: .bodyMedium)
        label.textAlignment = .left
        label.text = "group_transfer_ownership_menu_status_awaiting_recipient_confirmation".localized
        return label
    }()

    private lazy var bottomLine: UIView = {
        let view = UIView()
        view.backgroundColor = .componentStroke
        return view
    }()

    private lazy var infoLabel: UILabel = {
        let label = UILabel()
        label.textColor = .textColorPlaceholder
        label.font = .pingFangRegular(ofSize: .bodyMedium)
        label.textAlignment = .left
        label.numberOfLines = 0
        return label
    }()
}
