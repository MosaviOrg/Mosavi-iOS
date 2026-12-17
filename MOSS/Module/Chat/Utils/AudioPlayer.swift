//
//  AudioPlayer.swift
//  MOSS
//

import AVFoundation
import MossClientCore
import UIKit
import MossKit

class AudioPlayer: NSObject, AVAudioPlayerDelegate {

    enum VoicePlayBack: String {
        case speaker
        case earpiece
    }

    static let VoicePlayBackKey = "voice_playback_key"
    static var voicePlayBack: VoicePlayBack {
        get {
            if let value = KeyValueCache.shared.string(forKey: VoicePlayBackKey) {
                return VoicePlayBack(rawValue: value) ?? .earpiece
            }
            return .earpiece
        }
        set {
            KeyValueCache.shared.setObject(newValue.rawValue, forKey: VoicePlayBackKey)
        }
    }

    static let shared = AudioPlayer()

    private var player: AVAudioPlayer?
    private var completeBlock: ((Bool) -> Void)?

    private override init() {
        super.init()
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(callStatusDidChanged(_:)),
            name: .CallStatusDidChanged,
            object: nil
        )
    }

    var currentTime: TimeInterval {
        if let player {
            return player.currentTime
        }
        return 0
    }

    // Plays audio at the given path and enables proximity sensing.
    func playAudio(
        at path: String,
        fromTime time: TimeInterval = 0,
        complete: @escaping (Bool) -> Void
    ) {
        if isPlaying() {
            stopPlayingAudio()
        }
        completeBlock = complete

        // Configures the audio session.
        setupSession(useSpeaker: Self.voicePlayBack == .speaker)
        // Keep the repeated setup to handle occasional failure on the first session setup.
        setupSession(useSpeaker: Self.voicePlayBack == .speaker)

        // Enable proximity sensing when playback starts.
        setupProximityMonitoring(enable: true)

        do {
            player = try AVAudioPlayer(contentsOf: URL(fileURLWithPath: path))
            player?.delegate = self
            player?.currentTime = time
            player?.play()
        } catch {
            complete(false)
        }
    }

    // Stops playback and disables proximity sensing when there is no call.
    func stopPlayingAudio() {
        player?.stop()
        player = nil
        completeAudioPlay(success: false)

        // Update proximity sensing after playback stops.
        setupProximityMonitoring(enable: false)
    }

    // MARK: - Private

    // Returns whether playback is in progress.
    private func isPlaying() -> Bool {
        return player?.isPlaying == true
    }

    // Clear the closure after the completion callback.
    private func completeAudioPlay(success: Bool) {
        completeBlock?(success)
        completeBlock = nil
    }

    // Configures the audio session; output priority is headphones, receiver, speaker.
    private func setupSession(useSpeaker: Bool) {
        let session = AVAudioSession.sharedInstance()
        do {
            // Allow Bluetooth headsets / A2DP. Use playAndRecord to switch between receiver and speaker.
            let options: AVAudioSession.CategoryOptions = [.allowBluetoothHFP, .allowBluetoothA2DP]
            try session.setCategory(.playAndRecord, mode: .default, options: options)

            // Current audio route
            let currentRoute = session.currentRoute

            // 1) Headphones present (wired or Bluetooth) -> prefer headphones
            let hasHeadphones = currentRoute.outputs.contains { output in
                output.portType == .headphones ||
                output.portType == .bluetoothA2DP ||
                output.portType == .bluetoothLE ||
                output.portType == .bluetoothHFP
            }

            if hasHeadphones {
                // Using headphones; do not force speaker/receiver
                try session.overrideOutputAudioPort(.none)
            } else {
                // 2) No headphones: choose receiver (.none) or speaker (.speaker) based on the argument
                if useSpeaker {
                    try session.overrideOutputAudioPort(.speaker)
                } else {
                    try session.overrideOutputAudioPort(.none) // receiver
                }
            }

            try session.setActive(true)
        } catch {
            MSLogger.error("🛜🛜🛜 NetworkEnvironment: AudioPlayer setupSession error: \(error)", category: .network)
        }
    }

    // Updates the proximity sensing state.
    private func setupProximityMonitoring(enable: Bool) {
        // Keep the proximity sensing used by the call side during a call.
        if enable || ChatCallServiceInstance.status == .free {
            UIDevice.current.isProximityMonitoringEnabled = enable
        }
    }

    /// Stops voice message playback when a call starts.
    @objc private func callStatusDidChanged(_ notification: Notification) {
        guard let status = notification.userInfo?[CallStatusDidChangedNewStatusKey] as? CallStatus, status != .free else {
            return
        }

        DispatchQueue.main.async { [weak self] in
            self?.stopPlayingAudio()
        }
    }

    // MARK: - AVAudioPlayerDelegate

    // Update proximity sensing after playback finishes.
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        self.player = nil
        completeAudioPlay(success: true)

        // Update proximity sensing after playback finishes.
        setupProximityMonitoring(enable: false)
    }

    // End playback after a decode failure.
    func audioPlayerDecodeErrorDidOccur(_ player: AVAudioPlayer, error: Error?) {
        if let error = error {
            MSLogger.error("🛜🛜🛜 NetworkEnvironment: AudioPlayer play error: \(error)", category: .network)
        }
        self.player = nil
        completeAudioPlay(success: false)

        // Update proximity sensing after a decode failure.
        setupProximityMonitoring(enable: false)
    }
}
