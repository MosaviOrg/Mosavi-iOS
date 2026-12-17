//
//  ChatMessageNotificationCell.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit
import YYText

class ChatMessageNotificationCell: ChatMessageBaseCell {

    var notificationModel: MessageNotificationModel? {
        return cellModel as? MessageNotificationModel
    }

    var notificationView: ChatMsgNotificationView?

    internal var normalView: ChatMsgNotificationView?

    override func hideBARCountdown(isHidden: Bool) {
        super.hideBARCountdown(isHidden: isHidden)
        guard let notificationView else {
            return
        }
        if isHidden {
            setupConstraintsWithoutBARCountdown(view: notificationView)
        } else {
            setupConstraintsWithBARCountdown(view: notificationView)
        }
    }

    override func updateUI() {
        super.updateUI()
        setupNotificationView()
        updateText()
    }

    private func updateText() {
        if let notificationModel,
           let nsNotificationText = notificationModel.nsNotificationText {
            let attributedString = NSMutableAttributedString(attributedString: nsNotificationText)

            attributedString.yy_font = CHAT_NOTIFICATION_TEXT_FONT
            attributedString.yy_color = .textColorPlaceholder.resolvedAppearanceColor
            attributedString.yy_alignment = .center
            if let range = notificationModel.actionTextRange {
                attributedString.yy_setTextHighlight(
                    range,
                    color: notificationModel.actionTextColor,
                    backgroundColor: .clear
                ) { [weak self] _, _, _, _ in
                    self?.handleActionText()
                }
            }
            notificationView?.notificationLabel.attributedText = attributedString
        } else {
            notificationView?.notificationLabel.attributedText = nil
        }
    }

    private func handleActionText() {
        guard let notificationModel else {
            return
        }
        switch notificationModel.modelType {
        case .deletedHint:
            let pubkey = notificationModel.chatID
            ContactServiceInstance()?.checkAndSendRequest(with: pubkey)
        case .notification(let notificationMessage):
            switch notificationMessage {
            case .addAdmin:
                GroupService.pushGroupAdminList(groupId: notificationModel.chatID)
            case .channelAdminAdded:
                ChannelService.pushChannelAdminList(channelId: notificationModel.chatID)
            case .channelDescChanged:
                ChannelService.pushChannelInfo(channelId: notificationModel.chatID)
            default:
                break
            }
        default:
            break
        }
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        updateUI()
    }

    override func setupSubviews() {
        super.setupSubviews()
        countDownView.removeFromSuperview()
        wrapperView.addSubview(countDownView)
        containerView.addSubview(wrapperView)
    }

    override func buildConstraints() {
        super.buildConstraints()
        wrapperView.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview()
            make.centerX.equalToSuperview()
            make.left.greaterThanOrEqualToSuperview()
            make.right.lessThanOrEqualToSuperview()
        }
        countDownView.snp.remakeConstraints { make in
            make.width.height.equalTo(MessageCellBaseUI.Notification.countDownWH)
            make.left.equalToSuperview()
            make.centerY.equalToSuperview()
        }
    }

    lazy var wrapperView: UIView = {
        let view = UIView()
        return view
    }()
}
