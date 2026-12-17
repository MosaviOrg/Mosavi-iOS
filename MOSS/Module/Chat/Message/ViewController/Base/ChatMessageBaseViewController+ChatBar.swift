//
//  ChatMessageBaseViewController+ChatBar.swift
//  MOSS
//

import MossClientUI
import Foundation
import MossKit

private var chatBarKey: UInt8 = 0
extension ChatMessageBaseViewController {
    var chatBar: ChatBar {
        if let _chatBar {
            return _chatBar
        }
        return ChatBar()
    }

    private var _chatBar: ChatBar? {
        get {
            return objc_getAssociatedObject(self, &chatBarKey) as? ChatBar
        }
        set {
            objc_setAssociatedObject(self, &chatBarKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }

    func setupChatBar() {
        let chatEntity = manager?.chatEntity
        var config = ChatBarConfiguration()
        config.delegate = self
        config.initDraftData = chatEntity?.draftData
        let chatBar = ChatBar(configuration: config)
        view.addSubview(chatBar)
        _chatBar = chatBar

        if chatEntity?.isVoiceShown == true {
            chatBar.beginVoiceInput()
        } else {
            chatBar.reloadTextView()
        }
    }
}

extension ChatMessageBaseViewController: ChatBarDelegate {

    func textViewDidChanged(textData: Data?) {
        self.manager?.msgOperator.updateDraft(draftData: textData)
    }

    func textViewDidRequestSendText() {
        sendTextMessage()
    }

    func textViewWillSendText(text: String, originalAttributedString: NSAttributedString, mentionAll: Bool, mentionList: [String]) throws -> Bool {
        var quote: (id: String, pubkey: String)?
        if let quoteModel = chatBar.quoteMessageModel {
            quote = (quoteModel.messageID, quoteModel.userID)
        }
        let entity = try self.manager?.sender.sendText(plaintext: text, originalAttributedString: originalAttributedString, quote: quote, mentions: mentionList, isMentionAll: mentionAll)
        return entity != nil
    }

    func textViewDidSendSuccess() {
        updateChatBarHeight(textHeight: ChatMessageBaseUI.ChatBar.inputHeight)
        updateChatBarBottom()
        updateMessageView(needsLayout: false)
    }

    func statusWillChanged(from fromStatus: ChatBarStatus, to toStatus: ChatBarStatus) {
        if toStatus == currStatus {
            return
        }
        lastStatus = fromStatus
        currStatus = toStatus
        switch currStatus {
        case .none:
            morePanel?.dismiss(with: true)
            emojiPanel?.dismiss(with: true)
        case .voice:
            morePanel?.dismiss(with: true)
            emojiPanel?.dismiss(with: true)
        case .emoji:
            morePanel?.dismiss(with: false)
            emojiPanel?.showInView(view: view, with: true)
        case .more:
            emojiPanel?.dismiss(with: false)
            morePanel?.showInView(view: view, with: true)
        case .keyboard:
            morePanel?.dismiss(with: true)
            emojiPanel?.dismiss(with: true)
        }
        manager?.msgOperator.updateVoiceShown(isVoiceShown: currStatus == .voice)
    }

    func textViewHeightDidChanged(height: CGFloat) {
        updateChatBarHeight(textHeight: height)
        updateChatBarBottom()
        updateMessageView()
        if let count = manager?.data.count, count > 0 {
            scrollToBottom(animated: true, afterDelay: true)
        }
    }

    func chatBarDidCloseQuote() {}

    func startRecording() {
        if performBeforeSending() {
            // When intercepted by the pre-check, do not start recording; first restore the hold-to-talk button state.
            chatBar.resetTalkButton()
            return
        }

        AudioPlayer.shared.stopPlayingAudio()
        ChatILog("MessageBaseVC Start recording")
        AudioRecorder.shared.startRecording { [weak self] filePath, duration in
            guard let self else { return }
            guard recordViewShowing else { return }
            ChatILog("MessageBaseVC Recording completion filePath: \(filePath), time: \(duration)")
            self.dismissRecordView()
            if duration <= 1.0 {
                MSAlert.showToast(title: "audio_message_too_short_info".localized)
                return
            }
            do {
                _ = try sendRecord(filePath: filePath, duration: duration)
            } catch {
                ChatELog("MessageBaseVC sendRecord error: \(error)")
            }
        } progress: { [weak self] duration in
            guard let self else { return }
            if duration > 0.1 {
                showRecordView()
            }
            // Auto cancel or send voice if beyond MAX_TIME
            if duration > ChatBar.MAX_RECORD_TIME {
                if recordWillCancel == true {
                    didCancelRecording()
                } else {
                    finishedRecording()
                }
                chatBar.resetTalkButton()
            }
            updateRecordView(duration: duration)
        } cancel: { [weak self] in
            guard let self else { return }
            ChatILog("MessageBaseVC Recording cancel")
            self.dismissRecordView()
        }
    }

    func willCancelRecording(cancel: Bool) {
        self.updateRecordView(willCancel: cancel)
    }

    func didCancelRecording() {
        ChatILog("MessageBaseVC Cancel recording")
        AudioRecorder.shared.cancelRecording()
    }

    func finishedRecording() {
        ChatILog("MessageBaseVC Finish recording")
        AudioRecorder.shared.stopRecording()
    }

    func didInvokedMention() {
        if let groupVC = self as? ChatMessageGroupViewController {
            groupVC.showMentionUserList()
            return
        }
        if let channelVC = self as? ChatMessageChannelViewController {
            channelVC.showMentionUserList()
        }
    }
}
