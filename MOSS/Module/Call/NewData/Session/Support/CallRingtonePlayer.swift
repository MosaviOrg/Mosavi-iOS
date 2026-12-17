//
//  CallRingtonePlayer.swift
//  MOSS
//

import AudioToolbox
import AVFoundation
import Foundation
import StreamVideo
import StreamVideoSwiftUI
import UIKit

/// Distinguishes incoming ring from caller ringback.
enum CallRingtoneScenario {
    /// A normal incoming call configures the audio session and vibrates.
    case incoming
    /// Plays the ringback tone while the caller waits for the other party.
    case outgoing
}

/// Plays the looping ringtone while a call is waiting, and decides whether to vibrate by caller/callee scenario.
@MainActor
final class CallRingtonePlayer {
    /// System task used during background ringing.
    private var backgroundTask: UIBackgroundTaskIdentifier = .invalid
    /// The audio session used by the call ringtone.
    private let audioSession = AVAudioSession.sharedInstance()
    /// The current ringtone player.
    private let soundPlayer = CallSoundsPlayer()
    /// The interval between vibrations.
    private let interval: TimeInterval = 1.0
    /// Whether the ring loop is currently running.
    private var isRunning = false
    /// Distinguishes each ring round, ignoring delayed callbacks from the previous round.
    private var loopToken: UInt = 0
    /// Whether this player activated the audio session, used to decide whether to deactivate it when stopping the ring.
    private var hasActivatedAudioSession = false

    init() {
        let sounds = InjectedValues[\.sounds]
        let soundFile: Resource = "call_ringing.m4r"
        sounds.bundle = .main
        sounds.incomingCallSound = soundFile
        sounds.outgoingCallSound = soundFile
    }

    /// Starts playing the waiting ringtone by caller/callee scenario, using the currently selected audio output.
    func start(scenario: CallRingtoneScenario, audioDevice: CallAudioDevice) {
        guard isRunning == false else {
            return
        }
        CallILog("CallRingtonePlayer start, scenario: \(scenario), audioDevice: \(audioDevice)")
        isRunning = true
        loopToken &+= 1
        let token = loopToken

        backgroundTask = UIApplication.shared.beginBackgroundTask { [weak self] in
            Task { @MainActor in
                guard let self, self.shouldContinueLoop(token: token) else {
                    return
                }
                self.endBackgroundTask()
            }
        }
        activateAudioSession(audioDevice: audioDevice)
        if scenario == .incoming {
            triggerVibration(token: token)
            soundPlayer.playIncomingCallSound()
        } else {
            soundPlayer.playOutgoingCallSound()
        }
    }

    /// Switches between earpiece and speaker immediately while ringing; when not ringing, Stream handles it.
    func setAudioDevice(_ device: CallAudioDevice) {
        guard isRunning else {
            return
        }
        do {
            if device == .earpiece || device == .speakerphone {
                // When switching back to the built-in device, also select the built-in microphone, to avoid continuing to occupy a disconnected external input.
                let builtInMicrophone = audioSession.availableInputs?.first { $0.portType == .builtInMic }
                try audioSession.setPreferredInput(builtInMicrophone)
            }
            try applyAudioOutput(device)
        } catch {
            CallELog("CallRingtonePlayer failed to switch audio output: \(error)")
        }
    }

    /// Stops the ringtone, vibration and the corresponding background task.
    func stop() {
        stop(deactivatesAudioSession: true)
    }

    /// Stops the ringtone when Stream takes over, keeping the already activated audio session.
    func stopForMediaSessionHandoff() {
        stop(deactivatesAudioSession: false)
    }

    /// Decides, by the current stop scenario, whether to deactivate the audio session activated by the ringtone player.
    private func stop(deactivatesAudioSession: Bool) {
        guard isRunning else {
            return
        }
        isRunning = false
        loopToken &+= 1
        endBackgroundTask()
        soundPlayer.stopOngoingSound()
        if deactivatesAudioSession {
            deactivateAudioSessionIfNeeded()
        } else {
            // Stream has taken over the same shared AVAudioSession, so a later reset must not deactivate it again.
            hasActivatedAudioSession = false
        }
    }

    /// The ringtone is only played normally; the voice processing mode is configured by Stream when it starts media.
    private func activateAudioSession(audioDevice: CallAudioDevice) {
        do {
            let options: AVAudioSession.CategoryOptions = [.allowBluetoothHFP, .allowBluetoothA2DP]
            // The SDK has not started Voice I/O yet, and using .voiceChat now would lower the ringtone playback level.
            try audioSession.setCategory(.playAndRecord, mode: .default, options: options)
            try applyAudioOutput(audioDevice)
            try audioSession.setActive(true)
            hasActivatedAudioSession = true
        } catch {
            hasActivatedAudioSession = false
            CallELog("CallRingtonePlayer failed to activate audio session: \(error), \(audioSessionDescription)")
        }
    }

    /// Sets the output override according to the device selection.
    private func applyAudioOutput(_ device: CallAudioDevice) throws {
        let output: AVAudioSession.PortOverride = device == .speakerphone ? .speaker : .none
        try audioSession.overrideOutputAudioPort(output)
    }

    /// Performs one vibration and schedules the next.
    private func triggerVibration(token: UInt) {
        guard shouldContinueLoop(token: token) else {
            return
        }
        AudioServicesPlaySystemSound(kSystemSoundID_Vibrate)
        DispatchQueue.main.asyncAfter(deadline: .now() + interval) { [weak self] in
            self?.triggerVibration(token: token)
        }
    }

    /// Determines whether a callback still belongs to the current valid loop.
    private func shouldContinueLoop(token: UInt) -> Bool {
        isRunning && token == loopToken
    }

    /// Ends the current background task.
    private func endBackgroundTask() {
        guard backgroundTask != .invalid else {
            return
        }
        UIApplication.shared.endBackgroundTask(backgroundTask)
        backgroundTask = .invalid
    }

    /// Deactivates the audio session when the current session was activated by this component.
    private func deactivateAudioSessionIfNeeded() {
        guard hasActivatedAudioSession else {
            return
        }
        do {
            try audioSession.setActive(false, options: [.notifyOthersOnDeactivation])
        } catch {
            CallELog("CallRingtonePlayer failed to deactivate audio session: \(error), \(audioSessionDescription)")
        }
        hasActivatedAudioSession = false
    }

    /// Logs the audio configuration, route and volume.
    private var audioSessionDescription: String {
        let inputs = audioSession.currentRoute.inputs.map { $0.portType.rawValue }.joined(separator: ",")
        let outputs = audioSession.currentRoute.outputs.map { $0.portType.rawValue }.joined(separator: ",")
        return "category: \(audioSession.category.rawValue), mode: \(audioSession.mode.rawValue), " +
            "inputs: [\(inputs)], outputs: [\(outputs)], outputVolume: \(audioSession.outputVolume)"
    }
}
