//
//  ChatEmojiPanel.swift
//  MOSS
//

import SnapKit
import MossKit
import ISEmojiView

class ChatEmojiPanel: ChatBasePanel {

    enum Action {
        case emoji(text: String)
        case delete
        case send
    }

    typealias PanelActionBlock = (Action) -> Void
    var actionBlock: PanelActionBlock?

    override var panelHeight: CGFloat {
        return ChatMessageBaseUI.Panel.emojiPanelHeight + SAFE_AREA_INSETS.bottom
    }

    override func showInView(view: UIView, with animation: Bool) {
        emojiView.willShow()
        super.showInView(view: view, with: animation)
    }

    override func dismiss(with animation: Bool = true) {
        emojiView.willDismiss()
        super.dismiss(with: animation)
    }

    // MARK: - Action

    @objc private func deleteButtonTapped() {
        self.actionBlock?(.delete)
    }

    @objc private func sendButtonTapped() {
        self.actionBlock?(.send)
    }

    // MARK: - UI

    override func setupSubviews() {
        addSubview(emojiView)
        addSubview(deleteButton)
        addSubview(sendButton)
    }

    override func buildConstraints() {
        emojiView.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalToSuperview()
            make.height.equalTo(ChatMessageBaseUI.Panel.emojiViewHeight)
        }
        sendButton.snp.makeConstraints { make in
            make.top.equalTo(emojiView.snp.bottom)
            make.right.equalToSuperview().offset(-20)
            make.width.equalTo(52)
            make.height.equalTo(40)
        }
        deleteButton.snp.makeConstraints { make in
            make.top.equalTo(emojiView.snp.bottom)
            make.right.equalTo(sendButton.snp.left).offset(-10)
            make.width.equalTo(52)
            make.height.equalTo(40)
        }
    }

    lazy var emojiView: EmojiView = {
        let keyboardSettings = KeyboardSettings(bottomType: .categories)
        keyboardSettings.countOfRecentsEmojis = 20
        keyboardSettings.updateRecentEmojiImmediately = false
        let view = EmojiView(keyboardSettings: keyboardSettings)
        view.backgroundColor = .clear
        view.delegate = self
        return view
    }()

    lazy var deleteButton: CustomButton = {
        let button = CustomButton()
        button.image = .chatPanelDelete
        button.backgroundColor = .bgColorDelete
        button.layer.cornerRadius = 4
        button.layer.masksToBounds = true
        button.addTarget(self, action: #selector(deleteButtonTapped), for: .touchUpInside)
        return button
    }()

    lazy var sendButton: CustomButton = {
        let button = CustomButton()
        button.backgroundColor = .brand7
        button.layer.cornerRadius = 4
        button.layer.masksToBounds = true
        button.titleText = "universal_send_button".localized
        button.titleFont = .pingFangSemibold(ofSize: .markMedium)
        button.titleColor = .white
        button.addTarget(self, action: #selector(sendButtonTapped), for: .touchUpInside)
        return button
    }()
}

extension ChatEmojiPanel: EmojiViewDelegate {
    func emojiViewDidSelectEmoji(_ emoji: String, emojiView: ISEmojiView.EmojiView) {
        let action = Action.emoji(text: emoji)
        self.actionBlock?(action)
    }
}
