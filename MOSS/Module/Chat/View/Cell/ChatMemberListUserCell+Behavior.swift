//
//  ChatMemberListUserCell+Behavior.swift
//  MOSS
//

import MossClientDB
import Foundation
import SnapKit
import MossKit

extension ChatMemberListUserCell {
    func updateUI() {
        if let groupModel = model as? GroupChatMemberModel {
            updateUI(groupModel: groupModel)
        } else if let channelModel = model as? ChannelChatMemberModel {
            updateUI(channelModel: channelModel)
        } else if let model {
            updateUI(model: model)
        } else if let searchModel {
            updateUI(searchModel: searchModel)
        } else {
            avatarImageView.setLocalImage(nil, scene: .user)
            nameView.configure()
            descLabel.text = nil
            descLabel.attributedText = nil
            selectImageView.image = .groupMemberUnselect
            contentView.alpha = 1.0
        }
    }

    func applyStyle() {
        let isReadonly = layoutStyle == .readonly
        let isRemovable = layoutStyle == .removable

        selectImageView.isHidden = isReadonly
        detailButton.isHidden = !isRemovable

        avatarImageView.snp.remakeConstraints { make in
            if isReadonly {
                make.left.equalToSuperview().offset(ChatBaseUI.Member.contentLROffset)
            } else {
                make.left.equalTo(selectImageView.snp.right).offset(ChatBaseUI.Member.avatarOffset)
            }
            make.width.height.equalTo(ChatBaseUI.Member.avatarWH)
            make.centerY.equalToSuperview()
        }

        labelView.snp.remakeConstraints { make in
            make.left.equalTo(avatarImageView.snp.right).offset(ChatBaseUI.Member.avatarOffset)
            if isRemovable {
                make.right.equalTo(detailButton.snp.left).offset(-ChatBaseUI.Member.avatarOffset)
            } else {
                make.right.equalToSuperview().inset(ChatBaseUI.Member.avatarOffset)
            }
            make.centerY.equalTo(avatarImageView)
            make.top.equalTo(nameView)
            make.bottom.equalTo(descLabel)
        }
    }

    // MARK: - Action

    @objc
    func detailButtonAction() {
        if let model {
            ContactServiceInstance()?.pushContactProfile(with: model.pubkey)
        } else if let searchModel {
            ContactServiceInstance()?.pushContactProfile(with: searchModel.chatID)
        }
    }
}

private extension ChatMemberListUserCell {
    func updateUI(model: ChatMemberModel) {
        model.updateModel()
        avatarImageView.avatarURL = model.avatarURL

        nameView.configure(text: model.contactTitleText)
        descLabel.attributedText = nil
        descLabel.text = model.contactAliasText
        applyState(model.state)
    }

    func updateUI(groupModel: GroupChatMemberModel) {
        groupModel.updateModel()
        avatarImageView.avatarURL = groupModel.avatarURL

        nameView.configure(
            text: groupModel.userName,
            style: nameStyle(groupRole: groupModel.role)
        )
        descLabel.text = nil
        descLabel.attributedText = nil
        applyState(groupModel.state)
    }

    func updateUI(channelModel: ChannelChatMemberModel) {
        channelModel.updateModel()
        avatarImageView.avatarURL = channelModel.avatarURL

        nameView.configure(
            text: channelModel.userName,
            style: nameStyle(
                channelRole: channelModel.role,
                isAnonymous: channelModel.isAnonymous
            )
        )
        descLabel.attributedText = nil
        descLabel.text = channelModel.channelAliasText
        applyState(channelModel.state)
    }

    func updateUI(searchModel: SearchUserModel) {
        avatarImageView.avatarURL = searchModel.avatarURL
        nameView.configure(
            attributedText: searchModel.titleAttributeText,
            style: nameStyle(searchModel: searchModel)
        )
        descLabel.text = nil
        descLabel.attributedText = searchModel.descAttributeText

        applyState(searchModel.multiSelectState)
    }

    func applyState(_ state: ChatMemberModel.State) {
        switch state {
        case .disable:
            selectImageView.image = .groupMemberSelect
            contentView.alpha = SettingsServiceInstance.isDarkInterfaceStyle ? 0.5 : 0.3
        case .disabledUnselected:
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

    func applyState(_ state: SearchBaseModel.MultiSelectState) {
        switch state {
        case .disable:
            selectImageView.image = .groupMemberSelect
            contentView.alpha = SettingsServiceInstance.isDarkInterfaceStyle ? 0.5 : 0.3
        case .disabledUnselected:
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

    func nameStyle(groupRole: GroupMemberRole?) -> ChatMemberNameView.Style {
        guard let groupRole,
              let badgeStyle = ChatMemberRoleBadgeView.Style(groupRole: groupRole) else {
            return .normal
        }
        return .role(badgeStyle)
    }

    func nameStyle(
        channelRole: ChannelMemberRole?,
        isAnonymous: Bool = false
    ) -> ChatMemberNameView.Style {
        if isAnonymous {
            return .anonymous
        }
        guard let channelRole,
              let badgeStyle = ChatMemberRoleBadgeView.Style(channelRole: channelRole) else {
            return .normal
        }
        return .role(badgeStyle)
    }

    func nameStyle(searchModel: SearchUserModel) -> ChatMemberNameView.Style {
        if searchModel.channelMemberIsHidden {
            return .anonymous
        }
        if let channelMemberRole = searchModel.channelMemberRole {
            return nameStyle(channelRole: channelMemberRole)
        }
        if let groupMemberRole = searchModel.groupMemberRole {
            return nameStyle(groupRole: groupMemberRole)
        }
        return .normal
    }
}
