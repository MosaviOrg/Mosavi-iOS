//
//  ChatMessageBaseViewController+Panel.swift
//  MOSS
//

import MossKit

private var morePanelKey: UInt8 = 0
private var emojiPanelKey: UInt8 = 0
extension ChatMessageBaseViewController {
    var morePanel: ChatMorePanel? {
        get {
            return objc_getAssociatedObject(self, &morePanelKey) as? ChatMorePanel
        }
        set {
            objc_setAssociatedObject(self, &morePanelKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }

    var emojiPanel: ChatEmojiPanel? {
        get {
            return objc_getAssociatedObject(self, &emojiPanelKey) as? ChatEmojiPanel
        }
        set {
            objc_setAssociatedObject(self, &emojiPanelKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }

    func setupPanel() {
        guard let chatEntity else { return }
        morePanel = ChatMorePanel(chatId: chatEntity.id, chatType: chatEntity.type)
        morePanel?.delegate = self
        morePanel?.didSelectedAction = { [weak self] type in
            guard let self else { return }
            // Actions in the panel may reveal the user's identity, so chat-type-specific checks are completed before execution.
            performBeforeSending { [weak self] in
                self?.morePanelAction(actionType: type)
            }
        }

        emojiPanel = ChatEmojiPanel(chatId: chatEntity.id, chatType: chatEntity.type)
        emojiPanel?.delegate = self
        emojiPanel?.actionBlock = { [weak self] action in
            guard let self else { return }
            emojiPanelAction(action: action)
        }
    }

    func emojiPanelAction(action: ChatEmojiPanel.Action) {
        ChatILog("emojiPanelAction: \(action)")
        switch action {
        case .emoji(let text):
            chatBar.insertTextAtCursor(text)
        case .delete:
            chatBar.deleteBackward()
        case .send:
            sendTextMessage()
        }
    }

    func updateChatBar(keyboardHeight: CGFloat) {
        self.keyboardHeight = keyboardHeight
        UIView.animate(withDuration: ChatMessageBaseUI.Panel.animationDuration) {
            self.updateChatBarBottom()
            self.updateMessageView()
        }
    }
}

// MARK: - ChatPanelDelegate
extension ChatMessageBaseViewController: ChatPanelDelegate {
    func chatPanel(panel: any ChatPanelProtocol, didChangedHeight height: CGFloat) {
        updateChatBar(keyboardHeight: height)
        scrollToBottom(animated: true)
    }

    func chatPanelWillHide(panel: any ChatPanelProtocol, animated: Bool) {
        // Mac device has no keyboard
        if UIDevice.isMac {
            updateChatBar(keyboardHeight: 0)
            return
        }
        if currStatus == .none || currStatus == .voice {
            updateChatBar(keyboardHeight: 0)
        }
    }
}
