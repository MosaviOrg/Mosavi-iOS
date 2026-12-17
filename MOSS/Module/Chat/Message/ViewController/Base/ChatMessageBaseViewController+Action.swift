//
//  ChatMessageBaseViewController+Action.swift
//  MOSS
//

import Foundation
import MossKit
import MossNostrKit

extension ChatMessageBaseViewController {
    @objc func backButtonAction() {
        ChatILog("ChatMessageBaseViewController backButtonAction")
        navigationController?.popViewController(animated: true)
    }

    @objc func moreButtonAction() {
        ChatILog("ChatMessageBaseViewController moreButtonAction")
        ChatServiceInstance()?.pushChatDetail(chatId: config.chatId)
    }

    func morePanelAction(actionType: ChatMorePanelActionType) {
        ChatILog("ChatMessageBaseViewController morePanelAction: \(actionType)")
        switch actionType {
        case .album:
            showAlbumPicker()
        case .camera:
            if ChatCallServiceInstance.checkInCalling() == false {
                showCameraPicker()
            }
        case .contactCard:
            presentContactCard()
        case .voiceCall:
            beginCall(isVideo: false)
        case .videoCall:
            beginCall(isVideo: true)
        case .file:
            openDocumentPicker()
        case .groupCall:
            beginGroupCall()
        }
    }

    private func presentContactCard() {
        let config = PresentContactListConfiguration(
            enterFrom: .contactCard,
            chatId: config.chatId,
            confirmBlock: { [weak self] pubkey, text in
                self?.sendContactCard(pubkey: pubkey, text: text)
            }
        )
        ContactServiceInstance()?.presentContactList(config: config)
    }

    private func sendContactCard(pubkey: String, text: String?) {
        guard !performBeforeSending() else {
            return
        }
        _ = try? manager?.sender.sendContactCard(pubkey: pubkey)
        if let text, text.count > 0 {
            _ = try? manager?.sender.sendText(plaintext: text)
        }
    }

    @objc func beginCall(isVideo: Bool) {
        AudioPlayer.shared.stopPlayingAudio()
        endMessageEditing()
    }

    @objc func beginGroupCall() {
        AudioPlayer.shared.stopPlayingAudio()
        endMessageEditing()
    }
}
