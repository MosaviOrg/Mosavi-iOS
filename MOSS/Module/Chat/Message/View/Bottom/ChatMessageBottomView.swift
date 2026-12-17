//
//  ChatMessageBottomView.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import SnapKit
import MossKit

class ChatMessageBottomView: BaseView {
    enum Scene {
        case group
        case channel
    }

    let chatId: String
    let scene: Scene
    init(chatId: String, scene: Scene) {
        self.chatId = chatId
        self.scene = scene
        let width = SCREEN_WIDTH
        let height = 48.0
        super.init(frame: .init(x: 0.0, y: 0.0, width: width, height: height))
        backgroundColor = .bgColorSecondarycontainer
    }

    convenience init(groupId: String) {
        self.init(chatId: groupId, scene: .group)
    }

    convenience init(channelId: String) {
        self.init(chatId: channelId, scene: .channel)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func refreshUI(groupEntity: GroupMetadataEntity?) {
        guard scene == .group,
              groupEntity?.id == chatId else {
            return
        }
        if groupEntity?.disbanded == true {
            notinTipLabel.text = "group_chat_chat_disable_disbanded".localized
        } else {
            notinTipLabel.text = "group_chat_chat_disable_exited".localized
        }
    }

    func refreshUI(channelEntity: ChannelMetadataEntity?) {
        guard scene == .channel,
              channelEntity?.id == chatId else {
            return
        }
        if channelEntity?.disbanded == true {
            notinTipLabel.text = "channel_profile_manage_dissolve_channel_cannot_send_message_tip".localized
        } else {
            notinTipLabel.text = "channel_chat_cannot_send_after_leave_tip".localized
        }
    }

    override func setupSubviews() {
        addSubview(notinView)
        addSubview(separatorLine)
        notinView.addSubview(notinTipIcon)
        notinView.addSubview(notinTipLabel)
    }

    override func buildConstraints() {
        notinView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.left.equalTo(notinTipIcon.snp.left)
            make.right.equalTo(notinTipLabel.snp.right)
            make.height.equalTo(18.0)
        }
        separatorLine.snp.makeConstraints { make in
            make.left.top.right.equalToSuperview()
            make.height.equalTo(UIDevice.onePixel)
        }
        notinTipIcon.snp.makeConstraints { make in
            make.width.height.equalTo(18.0)
            make.centerY.equalToSuperview()
            make.right.equalTo(notinTipLabel.snp.left).offset(-8)
        }
        notinTipLabel.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.left.equalTo(notinTipIcon.snp.right).offset(8)
        }
    }

    lazy var notinView: UIView = {
        return UIView()
    }()

    lazy var notinTipIcon: UIImageView = {
        let imageView = UIImageView(image: .groupNotinTip)
        return imageView
    }()

    lazy var notinTipLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .bodySmall)
        label.textColor = .textColorPlaceholder
        label.text = "group_chat_chat_disable_exited".localized
        return label
    }()

    lazy var separatorLine: UIView = {
        let view = UIView()
        view.backgroundColor = .componentStroke
        return view
    }()
}
