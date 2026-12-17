//
//  ChatTabChatCell+Update.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import Foundation
import SnapKit
import SDWebImage

extension ChatTabChatCell {
    internal func updateUI() {
        guard let chatModel else { return }
        if chatModel.isSticky {
            normalColor = .bgColorSecondarycontainer
            highlightedColor = .bgColorSecondarycontainerActive
        } else {
            normalColor = .bgColorContainer
            highlightedColor = .bgColorContainerActive
        }
        updateBaseUI()
        updateDescView(chatModel: chatModel)
        updateRightView(chatModel: chatModel)
        updateSeparatorLine()
        updateBadge()
    }

    internal func updateBaseUI() {
        if let chatModel {
            updateAvatar(chatModel: chatModel)
        } else {
            avatarRenderKey = nil
            avatarImageView.image = nil
        }
        nameView.configure(
            text: chatModel?.name,
            icon: chatModel?.chatType == .channel ? .channelMark : nil
        )
        if let nameColor = chatModel?.nameColor {
            nameView.textColor = nameColor
        } else {
            nameView.textColor = .textColorSecondary
        }
    }

    private func updateDescView(chatModel: ChatModel) {
        switch chatModel.lastMsgType {
        case .none:
            descView.descType = .none
        case .draft(let text):
            descView.descType = .draft
            descView.descText = text
            descView.updateUI()
            return
        case .mention:
            descView.descType = .mention
        case .notice:
            descView.descType = chatModel.chatType == .channel ? .channelNotice : .notice
        case .joinRequest:
            descView.descType = .joinRequest
        }
        if let lastMessage = chatModel.lastMessage {
            switch lastMessage.state {
            case .pending:
                descView.sendState = .sending
            case .failed:
                descView.sendState = .error
            case .success:
                descView.sendState = .none
            }
        }
        descView.descText = chatModel.lastMsgText
        descView.descColor = chatModel.lastMsgColor
        descView.updateUI()
    }

    private func updateRightView(chatModel: ChatModel) {
        if let timeText = chatModel.timeText {
            timeLabel.isHidden = false
            timeLabel.text = timeText
        } else {
            timeLabel.isHidden = true
        }
        muteImageView.isHidden = !chatModel.isMute
        let groupCallData = ChatCallServiceInstance.currentGroupCallData
        let inCalling = groupCallData.keys.contains(chatModel.chatID)
        if inCalling == true {
            callImageView.isHidden = false
            let groupCallInfo = groupCallData[chatModel.chatID]
            let selfInCalling = groupCallInfo?.contains(where: { info in
                return info.pubkey == chatModel.pubkey && info.status == .calling
            })
            callImageView.image = selfInCalling == true ? .chatCellCallingGreen : .chatCellCallingGray
        } else {
            callImageView.isHidden = true
        }
        if callImageView.isHidden {
            muteImageView.snp.remakeConstraints { make in
                make.width.height.equalTo(ChatTabBaseUI.Chat.iconWH)
                make.right.equalTo(timeLabel)
                make.centerY.equalTo(descView)
            }
        } else {
            muteImageView.snp.remakeConstraints { make in
                make.width.height.equalTo(ChatTabBaseUI.Chat.iconWH)
                make.right.equalTo(callImageView.snp.left).offset(-4)
                make.centerY.equalTo(descView)
            }
        }
    }

    private func updateSeparatorLine() {
        let isSectionLast = chatModel?.isSectionLast == true
        separatorLine.snp.remakeConstraints { make in
            if isSectionLast {
                make.left.equalToSuperview()
            } else {
                make.left.equalTo(nameView)
            }
            make.bottom.right.equalToSuperview()
            make.height.equalTo(UIDevice.onePixel)
        }
    }

    private func updateBadge() {
        badgeView.isHidden = true
        guard let chatModel else {
            return
        }
        guard chatModel.badgeCount > 0 else {
            return
        }
        badgeView.isHidden = false
        if chatModel.hideBadgeCount {
            badgeLabel.isHidden = true
            badgeView.snp.remakeConstraints { make in
                make.width.height.equalTo(10.0)
                make.centerY.equalTo(avatarImageView.snp.top)
                make.centerX.equalTo(avatarImageView.snp.right)
            }
            badgeView.layer.cornerRadius = 5.0
        } else {
            badgeLabel.isHidden = false
            badgeLabel.text = chatModel.badgeText
            badgeLabel.snp.remakeConstraints { make in
                make.center.equalToSuperview()
            }
            badgeView.layer.cornerRadius = 8.0
            if chatModel.badgeCount <= 99 {
                badgeView.snp.remakeConstraints { make in
                    make.width.height.equalTo(16.0)
                    make.centerY.equalTo(avatarImageView.snp.top)
                    make.centerX.equalTo(avatarImageView.snp.right)
                }
            } else {
                badgeView.snp.remakeConstraints { make in
                    make.height.equalTo(16.0)
                    make.width.equalTo(badgeLabel).inset(-2)
                    make.centerY.equalTo(avatarImageView.snp.top)
                    make.centerX.equalTo(avatarImageView.snp.right)
                }
            }
        }
    }

    // MARK: - Avatar

    private func updateAvatar(chatModel: ChatModel) {
        let renderKey = avatarRenderKey(chatModel: chatModel)
        let isSameAvatar = avatarRenderKey == renderKey
        if isSameAvatar, avatarImageView.image != nil {
            return
        }

        let placeholderImage = avatarPlaceholderImage(chatType: chatModel.chatType)
        avatarRenderKey = renderKey
        avatarImageView.sd_setImage(
            with: chatModel.avatarUrl,
            placeholderImage: placeholderImage
        )
    }

    private func avatarRenderKey(chatModel: ChatModel) -> String {
        let avatarURLString = chatModel.avatarUrl?.absoluteString ?? ""
        return "\(chatModel.chatType.rawValue)_\(chatModel.chatID)_\(avatarURLString)"
    }

    private func avatarPlaceholderImage(chatType: ChatType) -> UIImage {
        switch chatType {
        case .channel:
            return .defaultChannelAvatar
        case .group:
            return .defaultGroupAvatar
        case .team:
            return .appTeam
        default:
            return .defaultAvatar
        }
    }
}
