//
//  ChannelChatListMultiChannelCell.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import MossKit
import SnapKit
import UIKit

class ChannelChatListMultiChannelCell: ChannelChatListChannelCell {

    func didSelectedCell() {
        channelEntity?.reverseMultiSelectState()
        updateUI()
    }

    override var isLastCell: Bool {
        didSet {
            separatorLine.snp.remakeConstraints { make in
                make.left.equalTo(isLastCell ? selectImageView : nameLabel)
                make.bottom.right.equalToSuperview()
                make.height.equalTo(UIDevice.onePixel)
            }
        }
    }

    override var nameLeftOffset: CGFloat {
        return super.nameLeftOffset + 20.0 + ChannelChatListBaseUI.lrPadding
    }

    override var nameSuffixIcon: UIImage? {
        switch channelEntity?.multiSelectDisableReason {
        case .currentUserAnonymousInChannel:
            return .channelMemberAnonymous
        case .channelAllMuted:
            return .channelAllMuted
        case .none:
            return nil
        }
    }

    override func updateUI() {
        super.updateUI()
        if let channelEntity {
            updateState(channelEntity: channelEntity)
        }
    }

    private func updateState(channelEntity: ChannelMetadataEntity) {
        switch channelEntity.multiSelectState {
        case .disable:
            selectImageView.image = .groupMemberUnselect
            contentView.alpha = SettingsServiceInstance.isDarkInterfaceStyle ? 0.5 : 0.3
        case .unselect:
            selectImageView.image = .groupMemberUnselect
            contentView.alpha = 1.0
        case .select:
            selectImageView.image = .groupMemberSelect
            contentView.alpha = 1.0
        }
    }

    override func setupSubviews() {
        super.setupSubviews()
        contentView.addSubview(selectImageView)
    }

    override func buildConstraints() {
        super.buildConstraints()
        selectImageView.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(ChannelChatListBaseUI.lrPadding)
            make.width.height.equalTo(20.0)
            make.centerY.equalToSuperview()
        }
        avatarView.snp.remakeConstraints { make in
            make.left.equalTo(selectImageView.snp.right).offset(ChannelChatListBaseUI.lrPadding)
            make.width.height.equalTo(ChannelChatListBaseUI.avatarWH)
            make.centerY.equalToSuperview()
        }
    }

    lazy var selectImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = .groupMemberUnselect
        return imageView
    }()
}
