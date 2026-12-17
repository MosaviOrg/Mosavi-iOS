//
//  ChatMessageBaseCell+Update.swift
//  MOSS
//

import MossKit
import SnapKit

extension ChatMessageBaseCell {

    @objc func updateUI() {
        updateBaseUI()
        updateViewStatus()
        if cellModel?.ownerType == .system {
            updateSystemUI()
        } else {
            updateNormalUI()
        }
        quoteView.quoteModel = cellModel?.quoteModel
    }

    func updateBaseUI() {
        if let userModel = cellModel?.userModel {
            avatarView.avatarURL = userModel.avatarURL
        } else {
            avatarView.avatarURL = nil
        }
        if let cellModel, cellModel.showsMemberInfoView {
            let userModel = cellModel.userModel
            nameView.configure(
                text: cellModel.showMemberName ? userModel.userName : nil,
                style: nameStyle(userModel: userModel)
            )
        } else {
            nameView.configure()
        }
        timeLabel.text = cellModel?.date.formatHM
    }

    private func updateViewStatus() {
        let isSystem = cellModel?.ownerType == .system
        avatarView.isHidden = isSystem
        nameView.isHidden = cellModel?.showsMemberInfoView != true
        timeLabel.isHidden = isSystem
        loadingView.isHidden = isSystem || cellModel?.sendStatus != .pending
        retryButton.isHidden = isSystem || cellModel?.sendStatus != .failed
        if loadingView.isHidden {
            loadingView.stop()
        } else {
            loadingView.play()
        }
        quoteView.isHidden = cellModel?.quoteModel == nil
    }

    private func updateSystemUI() {
        guard let cellModel else {
            return
        }
        containerView.snp.remakeConstraints { make in
            make.center.equalToSuperview()
            make.size.equalTo(cellModel.layoutModel.containerSize)
        }
    }

    private func updateNormalUI() {
        guard let cellModel else {
            return
        }
        let ownerSelf = cellModel.ownerType == .`self`
        let showsMemberInfoView = cellModel.showsMemberInfoView

        avatarView.snp.remakeConstraints { make in
            make.top.equalToSuperview().offset(MessageCellBaseUI.cellTBInset)
            make.width.height.equalTo(MessageCellBaseUI.avatarWH)
            if ownerSelf {
                make.right.equalToSuperview().inset(MessageCellBaseUI.cellLRInset)
            } else {
                make.left.equalToSuperview().offset(MessageCellBaseUI.cellLRInset)
            }
        }
        nameView.snp.remakeConstraints { make in
            make.top.equalTo(avatarView)
            make.left.equalTo(avatarView.snp.right).offset(MessageCellBaseUI.avatarContainerOffset)
            make.height.equalTo(cellModel.layoutModel.nameHeight)
            make.width.equalTo(MessageCellBaseUI.containerDefaultWidth)
        }
        containerView.snp.remakeConstraints { make in
            if showsMemberInfoView {
                make.top.equalTo(nameView.snp.bottom).offset(cellModel.layoutModel.nameBottomOffset)
            } else {
                make.top.equalTo(avatarView)
            }
            make.size.equalTo(cellModel.layoutModel.containerSize)
            if ownerSelf {
                make.right.equalTo(avatarView.snp.left).offset(-cellModel.layoutModel.containerAvatarOffset)
            } else {
                make.left.equalTo(avatarView.snp.right).offset(cellModel.layoutModel.containerAvatarOffset)
            }
        }
        timeLabel.snp.remakeConstraints { make in
            make.bottom.equalTo(containerView)
            if ownerSelf {
                make.right.equalTo(containerView.snp.left).offset(-MessageCellBaseUI.timeOffset)
            } else {
                make.left.equalTo(containerView.snp.right).offset(MessageCellBaseUI.timeOffset)
            }
        }
        retryButton.snp.remakeConstraints { make in
            make.width.height.equalTo(MessageCellBaseUI.statusViewWH)
            make.bottom.equalTo(timeLabel.snp.top)
            if ownerSelf {
                make.right.equalTo(timeLabel)
            } else {
                make.left.equalTo(timeLabel)
            }
        }
        quoteView.snp.remakeConstraints { make in
            make.top.equalTo(containerView.snp.bottom).offset(cellModel.layoutModel.quoteTopOffset)
            make.height.equalTo(cellModel.layoutModel.quoteSize.height)
            if cellModel.layoutModel.quoteSize.width > 0 {
                make.width.equalTo(cellModel.layoutModel.quoteSize.width)
            } else {
                make.width.equalTo(MessageCellBaseUI.containerDefaultWidth)
            }
            if ownerSelf {
                make.right.equalTo(containerView).inset(MessageCellBaseUI.Text.angleWidth)
            } else {
                make.left.equalTo(containerView).offset(MessageCellBaseUI.Text.angleWidth)
            }
        }
    }

}

private extension ChatMessageBaseCell {
    func nameStyle(userModel: MessageUserModel) -> ChatMemberNameView.Style {
        if let channelRole = userModel.channelMemberRole {
            guard let badgeStyle = ChatMemberRoleBadgeView.Style(channelRole: channelRole) else {
                return .normal
            }
            return .role(badgeStyle)
        }
        if let groupRole = userModel.groupMemberRole {
            guard let badgeStyle = ChatMemberRoleBadgeView.Style(groupRole: groupRole) else {
                return .normal
            }
            return .role(badgeStyle)
        }
        return .normal
    }
}
