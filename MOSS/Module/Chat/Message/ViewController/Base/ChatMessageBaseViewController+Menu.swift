//
//  ChatMessageBaseViewController+Menu.swift
//  MOSS
//

import MossClientUI
import MossKit

extension ChatMessageBaseViewController {
    func handleForwardMessage(model: MessageModel) {
        // For BAR messages, the switch decides whether forwarding is allowed.
        if model.isBARMessage, AppSettings.Chat.enableBARMessageForward == false {
            MSAlert.showToast(title: "chat_disappear_msg_forward_not_supported_toast".localized)
            return
        }
        forwardService?.presentMessageForwardPage(messageID: model.messageID)
    }

    func handleRecallMessage(model: MessageModel) {
        // recall must within two minutes
        guard model.date.isWithinXXMinutes(xx: 2) else {
            MSAlert.showToast(title: "chat_single_content_recall_timeout_inform".localized)
            return
        }
        let messageID = model.messageID
        var config = MSSheetConfiguration.default()
        config.titleText = "chat_single_content_recall_popup_desc".localized
        config.redButtonText = "universal_ok_button".localized
        config.redButtonAction = { [weak self] in
            self?.manager?.msgOperator.recall(id: messageID)
        }
        MSSheet.showSheet(config: config)
    }

    func handleDeleteMessage(model: MessageModel) {
        var config = MSSheetConfiguration.default()
        config.titleText = "chat_single_content_delete_popup_desc".localized
        config.redButtonText = "universal_ok_button".localized
        config.redButtonAction = { [weak self] in
            self?.manager?.msgOperator.delete(id: model.messageID, state: model.sendStatus)
        }
        MSSheet.showSheet(config: config)
    }

    func handleQuoteMessage(model: MessageModel) {
        chatBar.quoteMessageModel = model
        chatBar.textView.becomeFirstResponder()
    }

    func handleVoicePlayback() {
        AudioPlayer.shared.stopPlayingAudio()
        let playback = AudioPlayer.voicePlayBack
        if playback == .speaker {
            AudioPlayer.voicePlayBack = .earpiece
            MSAlert.showToast(title: "audio_message_speaker_off_toast".localized, imageName: "toast_earpiece")
        } else {
            AudioPlayer.voicePlayBack = .speaker
            MSAlert.showToast(title: "audio_message_speaker_on_toast".localized, imageName: "toast_speaker")
        }
    }

    func handleVideoSilentPlay(model: MessageModel) {
        guard let cell = model.delegate as? ChatMessageBaseCell else {
            return
        }
        openPhotoBrowser(cell: cell, model: model, silentPlay: true)
    }

}
