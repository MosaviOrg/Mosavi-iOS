//
//  AudioRecorder.swift
//  MOSS
//

import MossClientUI
import MossClientCore
import Foundation
import AVFoundation
import MossKit

class AudioRecorder: NSObject {

    static let shared = AudioRecorder()

    private var recorder: AVAudioRecorder?
    private var timer: Timer?

    typealias CompletionBlock = ((String, TimeInterval) -> Void)
    typealias ProgressBlock = (TimeInterval) -> Void
    typealias CancelBlock = (() -> Void)
    private var completionBlock: CompletionBlock?
    private var progressBlock: ProgressBlock?
    private var cancelBlock: CancelBlock?

    private var RECORD_FILE_PATH: String {
        let url = URL(fileURLWithPath: FileManager.default.cachesDirectory)
        return url.appendingPathComponent("audio_record.aac").path
    }

    private override init() {
        super.init()
        setupSession()
        setupRecorder()
    }

    /// Checks recording permission; cancels this recording after the first authorization.
    func startRecording(
        completion: @escaping CompletionBlock,
        progress: @escaping ProgressBlock,
        cancel: @escaping CancelBlock
    ) {
        let oldAuth = AVAudioSession.sharedInstance().recordPermission
        MediaAuthManager.checkRecordPermission { [weak self] granted in
            guard granted else {
                cancel()
                return
            }
            guard oldAuth != .undetermined else {
                cancel()
                return
            }
            guard let self else {
                return
            }

            self.completionBlock = completion
            self.progressBlock = progress
            self.cancelBlock = cancel

            if FileManager.default.fileExists(atPath: RECORD_FILE_PATH) {
                try? FileManager.default.removeItem(atPath: RECORD_FILE_PATH)
            }

            setupSession()

            let prepared = recorder?.prepareToRecord() ?? false
            MSLogger.info("🛜🛜🛜 NetworkEnvironment: AudioRecorder prepareToRecord: \(prepared)", category: .network)
            let started = recorder?.record() ?? false
            MSLogger.info("🛜🛜🛜 NetworkEnvironment: AudioRecorder record started: \(started), isRecording: \(recorder?.isRecording ?? false)", category: .network)

            if let timer = timer, timer.isValid {
                timer.invalidate()
            }

            timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
                guard let self else {
                    return
                }
                self.recorder?.updateMeters()
                if let currentTime = self.recorder?.currentTime {
                    self.progressBlock?(currentTime)
                }
            }
        }
    }

    func stopRecording() {
        timer?.invalidate()
        timer = nil
        let time = recorder?.currentTime ?? 0
        recorder?.stop()
        inactiveSession()
        completionBlock?(RECORD_FILE_PATH, CGFloat(time))
        completionBlock = nil
    }

    func cancelRecording() {
        timer?.invalidate()
        timer = nil
        recorder?.stop()
        inactiveSession()
        cancelBlock?()
        cancelBlock = nil
    }

    // MARK: - Private

    private func inactiveSession() {
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setActive(false)
        } catch {
            MSLogger.error("🛜🛜🛜 NetworkEnvironment: Error inactive AVAudioSession: \(error)", category: .network)
        }
    }

    private func setupSession() {
        let session = AVAudioSession.sharedInstance()
        do {
            // Only enable recording-capable Bluetooth (HFP); do not use A2DP (playback only, no microphone support)
            let options: AVAudioSession.CategoryOptions = [.allowBluetoothHFP]

            // Use playAndRecord to ensure switching between Bluetooth/receiver/speaker
            try session.setCategory(.playAndRecord, mode: .voiceChat, options: options)
            try session.setPreferredIOBufferDuration(0.02)
            try session.setActive(true, options: [.notifyOthersOnDeactivation])
        } catch {
            MSLogger.error("🛜🛜🛜 NetworkEnvironment: Error creating AVAudioSession: \(error)", category: .network)
        }
    }

    private func setupRecorder() {
        guard recorder == nil else {
            return
        }

        let settings: [String: Any] = [
            AVFormatIDKey: kAudioFormatMPEG4AAC,
            AVSampleRateKey: 44100,
            AVNumberOfChannelsKey: 1,
            AVLinearPCMBitDepthKey: 16,
            AVEncoderAudioQualityKey: AVAudioQuality.medium.rawValue
        ]

        do {
            recorder = try AVAudioRecorder(url: URL(fileURLWithPath: RECORD_FILE_PATH), settings: settings)
            recorder?.delegate = self
            recorder?.isMeteringEnabled = true
        } catch {
            MSLogger.error("🛜🛜🛜 NetworkEnvironment: Error initializing recorder: \(error)", category: .network)
        }
    }
}

// MARK: - AVAudioRecorderDelegate
extension AudioRecorder: AVAudioRecorderDelegate {
    func audioRecorderDidFinishRecording(_ recorder: AVAudioRecorder, successfully flag: Bool) {
        MSLogger.info("🛜🛜🛜 NetworkEnvironment: AudioRecorder DidFinish: \(flag)", category: .network)
    }

    func audioRecorderEncodeErrorDidOccur(_ recorder: AVAudioRecorder, error: (any Error)?) {
        MSLogger.error("🛜🛜🛜 NetworkEnvironment: AudioRecorder EncodeError: \(String(describing: error))", category: .network)
    }
}
