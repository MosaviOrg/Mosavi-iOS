//
//  MessageVoiceModel.swift
//  MOSS
//

import MossClientNet
import MossClientCore
import MossClientDB
import UIKit

protocol MessageVoiceModelDelegate: AnyObject {
    func modelVoicePlay()
    func modelVoiceStop()
}

class MessageVoiceModel: MessageModel {

    weak var voiceDelegate: MessageVoiceModelDelegate?

    /// Firstly use local voice if owner is current user
    var localPathURL: URL?
    var localFileExists: Bool {
        guard let localPath = localPathURL?.path else {
            return false
        }
        return FileManager.default.fileExists(atPath: localPath)
    }

    /// Use voice cache url to play
    var voiceCacheURL: URL? {
        guard let voiceURL = voiceURL else {
            return nil
        }
        return ktvCacheService.cacheURL(url: voiceURL)
    }
    var voiceCacheExists: Bool {
        guard let voiceURL = voiceURL else {
            return false
        }
        return ktvCacheService.cacheExists(url: voiceURL)
    }

    private var voiceURL: URL?

    /// ms
    var duration: TimeInterval = 0
    var durationText: String {
        return "\(Int(duration / 1000))\""
    }

    // MARK: - Play

    var isPlayed: Bool = true
    var isPlaying: Bool = false
    var playTime: TimeInterval = 0

    public func playVoice() {
        isPlayed = true
        isPlaying = true
        voiceDelegate?.modelVoicePlay()
    }

    public func stopVoice() {
        isPlaying = false
        voiceDelegate?.modelVoiceStop()
    }

    // MARK: - Download
    func predownloadVoice(completion: ((Bool, URL?) -> Void)? = nil) {
        guard let voiceURL = voiceURL else {
            MSLogger.error("Voice model download voice error: Invalid voice URL", category: .network)
            completion?(false, nil)
            return
        }
        if ktvCacheService.cacheExists(url: voiceURL) {
            completion?(true, ktvCacheService.cacheURL(url: voiceURL))
            return
        }
        ktvCacheService.prepare(url: voiceURL) { cacheURL, error in
            if let error {
                MSLogger.error("Voice model download voice error: \(error)", category: .network)
                completion?(false, nil)
            } else {
                MSLogger.info("Voice model download voice success url: \(String(describing: cacheURL))", category: .network)
                completion?(true, cacheURL)
            }
        }
    }

    // MARK: - override

    override var quoteText: String {
        let prefix = super.quoteText
        let tag = "[\("message_tag_audio".localized)]"
        return prefix + " " + tag + " " + durationText
    }

    override var cellQuoteText: String {
        return quoteText
    }

    override func updateWithEntity(entity: MessageEntity) {
        super.updateWithEntity(entity: entity)
        if let extra = entity.extra {
            if let relativePath = extra.media?.localPath {
                let absolutePath = FileManager.getAbsolutePath(relativePath)
                if !absolutePath.isEmpty {
                    localPathURL = URL(fileURLWithPath: absolutePath)
                }
            }
            if let isPlayed = extra.isPlayed {
                self.isPlayed = isPlayed
            }
        }
        duration = TimeInterval(entity.duration ?? 0)
        if sendStatus == .success {
            voiceURL = URL(string: entity.plaintext)
        }
        // Cache voice if local file not exist
        if !localFileExists {
            predownloadVoice()
        }
    }

    let TEXT_MIN_WIDTH = 20.0
    let TEXT_MAX_WIDTH = 200.0
    let MIN_TEXT_HEIGHT = MessageCellBaseUI.Text.minHeight
    let TEXT_EDGES_INSET = MessageCellBaseUI.Text.edgeInset
    let ANGLE_WIDTH = MessageCellBaseUI.Text.angleWidth
    let VOICE_OFFSET = MessageCellBaseUI.Media.voiceIconOffset
    let VOICE_ICON_WH = MessageCellBaseUI.Media.voiceIconWH

    /// Layout three parts: angle, voice icon, duration
    /// - Duration text width dynamic calculate, min 1s~2s 30pt
    /// - 1s ~ 10s: every 1s add 10pt, max 10s+ 120pt
    /// - 10s ~ 60s: every 10s add 20pt, max 50s+ 200pt
    override func calculateLayout() {
        super.calculateLayout()
        layoutModel.containerAvatarOffset = ANGLE_WIDTH
        var textWidth = TEXT_MIN_WIDTH
        if duration <= 0 {
            textWidth = TEXT_MIN_WIDTH + 10
        } else if duration < 10*1000 {
            textWidth = TEXT_MIN_WIDTH + (duration / 1000) * 10
        } else {
            textWidth = TEXT_MIN_WIDTH + 100.0 + (duration / 10000 - 1) * 20
        }
        textWidth = min(ceil(textWidth), TEXT_MAX_WIDTH)
        let textSize = layoutModel.textRect(text: durationText, maxWidth: textWidth).size
        let width = textWidth + VOICE_ICON_WH + VOICE_OFFSET + ANGLE_WIDTH
        let height = max(ceil(textSize.height) + TEXT_EDGES_INSET * 2.0, MIN_TEXT_HEIGHT)
        layoutModel.containerSize = .init(width: width, height: height)
    }

    override var debugDescription: String {
        var result = ""
        result += "duration: \(duration) ms\n"
        result += "localPathURL: \(localPathURL?.absoluteString ?? "")\n"
        result += "voiceURL: \(voiceURL?.absoluteString ?? "")\n"
        result += super.debugDescription
        return result
    }
}
