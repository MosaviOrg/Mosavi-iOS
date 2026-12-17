//
//  ChatMessageBaseViewController+Audio.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import Foundation
import MossKit

extension ChatMessageBaseViewController {

    // MARK: - Record

    private static var voiceRecordViewKey: UInt8 = 0
    private var voiceRecordView: VoiceRecordView? {
        get {
            objc_getAssociatedObject(self, &Self.voiceRecordViewKey) as? VoiceRecordView
        }
        set {
            objc_setAssociatedObject(self, &Self.voiceRecordViewKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }

    internal var recordViewShowing: Bool {
        return voiceRecordView?.superview != nil
    }

    internal var recordWillCancel: Bool? {
        return voiceRecordView?.willCancel
    }

    internal func showRecordView() {
        if self.voiceRecordView == nil {
            let voiceRecordView = VoiceRecordView()
            self.navigationController?.view.addSubview(voiceRecordView)
            self.voiceRecordView = voiceRecordView
        }
    }

    internal func updateRecordView(duration: TimeInterval? = nil, willCancel: Bool? = nil) {
        guard let voiceRecordView = self.voiceRecordView else {
            return
        }
        if let duration {
            voiceRecordView.recordTime = duration
        }
        if let willCancel {
            voiceRecordView.willCancel = willCancel
        }
    }

    internal func dismissRecordView() {
        if let voiceRecordView = self.voiceRecordView {
            voiceRecordView.removeFromSuperview()
            self.voiceRecordView = nil
        }
    }

    // MARK: - Send

    /// Move file to audio folder and send
    internal func sendRecord(filePath: String, duration: TimeInterval) throws -> MessageEntity? {
        guard !performBeforeSending() else {
            return nil
        }
        // move file to audio folder
        let audioFullPath = try getAudioFilePath(filePath)
        try FileManager.default.moveItem(at: filePath, to: audioFullPath)
        let relativePath = FileManager.getRelativePath(audioFullPath)

        return try manager?.sender.sendAudio(url: relativePath, duration: Int(duration * 1000))
    }

    /// Gets the absolute path of the audio file.
    /// - Parameter
    ///   - originalPath: Absolute path of the original audio file.
    /// - Returns: AudioCachePath + <currentTimeMillis>.<ext>
    private func getAudioFilePath(_ originalPath: String) throws -> String {
        guard let pubkey = manager?.keyPair.publicKeyHex else {
            throw ChatMsgSendSerivceError.noKeyPair
        }
        let audioCachePath = MessageUtils.userAudioCachePath(pubkey: pubkey)
        let currentTimeMillis = Date().currentTimeMillis
        let ext = originalPath.split(separator: ".").last ?? "m4a"

        let filepath = audioCachePath + "/" + String(currentTimeMillis) + "." + ext
        return filepath
    }

    // MARK: - Play
    internal func playVoice(with model: MessageVoiceModel) {
        if ChatCallServiceInstance.checkInCalling() == true {
            return
        }
        let isPlaying = model.isPlaying
        AudioPlayer.shared.stopPlayingAudio()
        let voiceModels = manager?.data.filter({ model in
            return model.messageType.semanticType == .voice
        })
        // stop all old model voice play
        voiceModels?.forEach { model in
            if let voiceModel = model as? MessageVoiceModel {
                voiceModel.stopVoice()
            }
        }
        // Return if model is playing
        if isPlaying {
            return
        }

        // When a voice message is tapped, record whether it was unplayed.
        let isNewVoice = !model.isPlayed

        // begin new model voice play
        model.playVoice()
        manager?.msgOperator.updateVoicePlayed(id: model.messageID, chatId: model.chatID)
        var filePath: String
        if model.localFileExists, let localFileURL = model.localPathURL {
            filePath = localFileURL.path
            playVoiceAudio(model: model, filePath: filePath, newVoice: isNewVoice)
        } else if model.voiceCacheExists, let cacheURL = model.voiceCacheURL {
            filePath = cacheURL.path
            playVoiceAudio(model: model, filePath: filePath, newVoice: isNewVoice)
        } else {
            model.predownloadVoice { [weak self, weak model] success, cacheURL in
                guard let self else { return }
                guard let model else { return }
                DispatchQueue.asyncMain {
                    if success, let cacheURL {
                        self.playVoiceAudio(model: model, filePath: cacheURL.path, newVoice: isNewVoice)
                    } else {
                        model.stopVoice()
                        MSAlert.showNetworkErrorToast()
                    }
                }
            }
        }
    }

    private func playVoiceAudio(model: MessageVoiceModel, filePath: String, newVoice: Bool) {
        guard model.isPlaying else {
            return
        }
        AudioPlayer.shared.playAudio(at: filePath, fromTime: model.playTime) { [weak model] finish in
            let currentTime = AudioPlayer.shared.currentTime
            ChatILog("MessageBaseVC play audio finish \(finish), currentTime: \(currentTime)")
            // Record model playtime
            model?.playTime = currentTime
            model?.stopVoice()
            // Play voice messages continuously.
            // Voice playback may be interrupted (e.g. by a call); in that case finish=false and the next voice message should not auto-play.
            if let model, finish == true, newVoice == true, currentTime == 0.0 {
                self.autoPlay(current: model)
            }
        }
    }

    private func autoPlay(current model: MessageVoiceModel) {
        // All voice messages from others.
        guard let modelList = self.manager?.data
            .compactMap({ $0 as? MessageVoiceModel })
            .filter({ $0.ownerType == .other }) else {
            return
        }
        guard let currentIndex = modelList.firstIndex(where: { $0.messageID == model.messageID }) else {
            return
        }
        // The message list is inverted, so the next message index is index - 1.
        let nextIndex = currentIndex - 1
        // The next voice message must be unplayed.
        guard let nextModel = modelList.value(of: nextIndex), nextModel.isPlayed == false else {
            return
        }

        DispatchQueue.main.async {
            self.playVoice(with: nextModel)
        }
    }
}
