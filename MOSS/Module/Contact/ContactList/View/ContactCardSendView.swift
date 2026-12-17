//
//  ContactCardSendView.swift
//  MOSS
//

import MossClientUI
import MossClientNet
import MossClientDB
import UIKit
import SnapKit
import LEEAlert
import SDWebImage
import MossKit
import MossNostrKit
import UITextView_Placeholder

class ContactCardSendView: BaseView {

    var confirmBlock: ((String?) -> Void)?

    // Send to which chat
    let chatEntity: ChatEntity
    // Card chat info
    let cardChatEntity: ChatEntity

    init(chatEntity: ChatEntity, cardChatEntity: ChatEntity) {
        self.chatEntity = chatEntity
        self.cardChatEntity = cardChatEntity
        super.init(frame: .init(x: 0, y: 0, width: SCREEN_WIDTH, height: SCREEN_HEIGHT))
        updateUI()
    }

    override init(frame: CGRect) {
        fatalError("init(coder:) has not been implemented")
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    let alertWidth = min(SCREEN_WIDTH * 0.75, 320.0)
    let contanerWidth = min(SCREEN_WIDTH * 0.75, 320.0) - 16.0 * 2.0

    // MARK: Show & dismiss
    public func show(in view: UIView) {
        let alert = LEEAlert.alert()
        let isDark = SettingsServiceInstance.isDarkInterfaceStyle
        _ = alert.config
            .leeUserInterfaceStyle(isDark ? .dark : .light)
            .leeHeaderInsets(.init(top: 24, left: 20, bottom: 8, right: 20))
            .leeCornerRadius(6.0)
            .leeMaxWidth(alertWidth)
            .leeAddTitle { label in
                label.text = "chat_sent_to_popup_title".localized
                label.font = .pingFangRegular(ofSize: .bodyLarge)
                label.textColor = .textColorPrimary
                label.textAlignment = .left
            }.leeItemInsets(.zero).leeAddCustomView { view in
                view.view = self.chatInfoView
            }.leeItemInsets(.init(top: 0, left: 4, bottom: 8, right: 4)).leeAddCustomView { view in
                view.view = self.contactInfoView
            }.leeItemInsets(.init(top: 0, left: 4, bottom: 4, right: 4)).leeAddCustomView { view in
                view.view = self.textView
            }.leeItemInsets(.init(top: 0, left: 4, bottom: 8, right: 4)).leeAddAction { [self] action in
                action.font = .pingFangSemibold(ofSize: .markLarge)
                action.titleColor = .textColorPrimary
                action.title = "universal_cancel_button".localized
                action.borderColor = .bgColorSecondarycontainerActive
                action.borderWidth = UIDevice.onePixel
                action.height = 56.0
                action.clickBlock = { [weak self] in
                    self?.dismiss()
                }
            }.leeAddAction { [self] action in
                action.font = .pingFangSemibold(ofSize: .markLarge)
                action.titleColor = .brand7
                action.title = "send_request_send_button".localized
                action.borderColor = .bgColorSecondarycontainerActive
                action.borderWidth = UIDevice.onePixel
                action.height = 56.0
                action.clickBlock = { [weak self] in
                    self?.confirm()
                }
            }.leeShow()
    }

    private func dismiss() {
        LEEAlert.close()
    }

    private func confirm() {
        LEEAlert.close()
        confirmBlock?(textView.text)
    }

    private func updateUI() {
        switch chatEntity.type {
        case .dm:
            if let userEntity = UserMetadataOpr.shared.find(pubkey: chatEntity.id) {
                chatAvatarImage.sd_setImage(with: userEntity.pictureURL, placeholderImage: .defaultAvatar)
                chatInfoLabel.text = userEntity.aliasUserName
            }
        case .channel:
            if let channelEntity = ChannelMetadataOpr.shared.find(id: chatEntity.id) {
                chatAvatarImage.sd_setImage(with: channelEntity.avatarURL, placeholderImage: .defaultChannelAvatar)
                chatInfoLabel.text = channelEntity.channelName
            }
        case .group:
            if let groupEntity = GroupMetadataOpr.shared.find(id: chatEntity.id) {
                chatAvatarImage.sd_setImage(with: groupEntity.avatarURL, placeholderImage: .defaultGroupAvatar)
                chatInfoLabel.text = groupEntity.name
            }
        case .team:
            break
        }
        switch cardChatEntity.type {
        case .dm:
            if let userEntity = UserMetadataOpr.shared.find(pubkey: cardChatEntity.id) {
                contactInfoLabel.text = "[\("message_tag_contact".localized)] " + userEntity.aliasUserName
            } else {
                contactInfoLabel.text = "[\("message_tag_contact".localized)] " + NostrUtils.shortenPubkey(cardChatEntity.id)
            }
        case .channel:
            if let channelEntity = ChannelMetadataOpr.shared.find(id: cardChatEntity.id) {
                contactInfoLabel.text = "[\("message_tag_channel_card".localized)] " + channelEntity.channelName
            }
        case .group:
            if let groupEntity = GroupMetadataOpr.shared.find(id: cardChatEntity.id) {
                contactInfoLabel.text = "[\("message_tag_group_card".localized)] " + (groupEntity.name ?? "")
            }
        case .team:
            break
        }
    }

    private func reloadTextView() {
        let textHeight = textView.sizeThatFits(.init(width: textView.width, height: .greatestFiniteMagnitude)).height
        let viewHeight = min(max(textHeight, textViewMinHeight), textViewMaxHeight)
        textView.isScrollEnabled = textHeight > viewHeight
        if viewHeight != textView.height {
            // change text view height
            UIView.animate(withDuration: 0.2) { [weak self] in
                self?.textView.height = viewHeight
            } completion: { [weak self] _ in
                if textHeight > viewHeight {
                    self?.textView.contentOffset = .init(x: 0, y: textHeight - viewHeight)
                }
            }
        } else {
            if textHeight > viewHeight {
                textView.contentOffset = .init(x: 0, y: textHeight - viewHeight)
            }
        }
    }

    // MARK: - UI
    override func setupSubviews() {
        chatInfoView.addSubview(chatAvatarImage)
        chatInfoView.addSubview(chatInfoLabel)
        chatInfoView.addSubview(chatInfoArrow)
        chatInfoView.addSubview(separatorLine)

        contactInfoView.addSubview(contactInfoLabel)
    }

    override func buildConstraints() {
        chatAvatarImage.snp.makeConstraints { make in
            make.width.height.equalTo(38.0)
            make.centerY.equalToSuperview()
            make.left.equalToSuperview().offset(4)
        }
        chatInfoArrow.snp.makeConstraints { make in
            make.width.height.equalTo(24.0)
            make.right.equalToSuperview().offset(-4)
            make.centerY.equalToSuperview()
        }
        chatInfoLabel.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.left.equalTo(chatAvatarImage.snp.right).offset(8)
            make.right.equalTo(chatInfoArrow.snp.left).offset(-8)
        }
        separatorLine.snp.makeConstraints { make in
            make.bottom.equalToSuperview()
            make.left.equalTo(chatAvatarImage)
            make.right.equalTo(chatInfoArrow)
            make.height.equalTo(UIDevice.onePixel)
        }

        contactInfoLabel.snp.makeConstraints { make in
            make.height.equalTo(32.0)
            make.left.equalToSuperview().offset(4)
            make.right.equalToSuperview().offset(-8)
            make.centerY.equalToSuperview()
        }
    }

    // MARK: chat info
    lazy var chatInfoView: UIView = {
        let view = UIView(frame: .init(x: 0, y: 0, width: contanerWidth, height: 56.0))
        return view
    }()

    lazy var chatAvatarImage: UIImageView = {
        let imageView = UIImageView()
        imageView.layer.cornerRadius = 4.0
        return imageView
    }()

    lazy var chatInfoLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleMedium)
        label.textColor = .textColorPrimary
        return label
    }()

    lazy var chatInfoArrow: UIImageView = {
        let imageView = UIImageView(image: .rightArrow24)
        imageView.isHidden = true
        return imageView
    }()

    lazy var separatorLine: UIView = {
        let line = UIView()
        line.backgroundColor = .componentStroke
        return line
    }()

    // MARK: contact info
    lazy var contactInfoView: UIView = {
        let view = UIView(frame: .init(x: 0, y: 0, width: contanerWidth, height: 32.0))
        return view
    }()

    lazy var contactInfoLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .bodyMedium)
        label.textColor = .textColorDisabled
        return label
    }()

    let textViewMinHeight = 28.0
    let textViewMaxHeight = 55.0
    lazy var textView: UITextView = {
        let textView = UITextView(frame: .init(x: 0, y: 0, width: contanerWidth, height: textViewMinHeight))
        textView.layer.cornerRadius = 6.0
        textView.backgroundColor = .bgColorSecondarycontainer
        textView.textContainerInset = .init(top: 5, left: 8, bottom: 5, right: 8)
        textView.font = .pingFangRegular(ofSize: .bodyMedium)
        textView.placeholderColor = .textColorDisabled
        textView.placeholder = "chat_sent_to_popup_input_sug".localized
        textView.textColor = .textColorPrimary
        textView.scrollsToTop = false
        textView.returnKeyType = .done
        textView.delegate = self
        return textView
    }()

}

extension ContactCardSendView: UITextViewDelegate {
    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        if text == "\n" {
            textView.resignFirstResponder()
            return false
        }
        return true
    }

    func textViewDidChange(_ textView: UITextView) {
        reloadTextView()
    }
}
