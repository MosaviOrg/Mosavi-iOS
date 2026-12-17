//
//  StreamCallMediaController+Audio.swift
//  MOSS
//

import AVFoundation
import Foundation
import StreamVideo

@MainActor
extension StreamCallMediaController {
    // MARK: - Media Control

    /// Syncs the final microphone, camera and orientation saved by the Session to Stream.
    func updateInputs(_ settings: CallMediaSettings) async throws {
        guard isJoined, let call else {
            throw StreamCallMediaControllerError.invalidCallState
        }
        if settings.microphoneEnabled {
            try await call.microphone.enable()
        } else {
            try await call.microphone.disable()
        }
        try await updateCamera(settings)
    }

    /// Syncs the camera toggle and orientation currently saved by the Session to the already joined Stream Call.
    func updateCamera(_ settings: CallMediaSettings) async throws {
        guard isJoined, let call else {
            throw StreamCallMediaControllerError.invalidCallState
        }
        if settings.cameraEnabled {
            try await call.camera.enable()
        } else {
            try await call.camera.disable()
        }
        let expectedDirection: CameraPosition = settings.cameraPosition == .front ? .front : .back
        if call.camera.direction != expectedDirection {
            try await call.camera.flip()
        }
    }

    /// Maps the audio device chosen on the page to a Stream speaker operation.
    func setAudioDevice(_ device: CallAudioDevice) async {
        guard !isClosed else {
            return
        }
        guard let call else {
            // Before the Stream Call is created, keep the Session's selection and apply it through the join settings after creation.
            // Do not write the actual route at this point back to the page, to avoid reverting the user's choice to the earpiece.
            return
        }
        do {
            switch device {
            case .speakerphone:
                try await call.speaker.enableSpeakerPhone()
            case .earpiece:
                try await call.speaker.disableSpeakerPhone()
            case .bluetooth, .wired:
                // External devices are determined by the current AVAudioSession route, and are not forcibly overridden with the built-in device.
                break
            }
            // The system route may not be stable when the Stream operation returns; keep the page's target icon,
            // and later calibrate the actual device through valid route change notifications.
        } catch {
            CallELog("StreamCallMediaController failed to update audio device: \(error)")
            // If the SDK switch fails, revert the optimistic update already shown on the page.
            syncCurrentAudioOutput()
        }
    }

    // MARK: - Audio Route

    /// Reads the current system output, so the incoming call page can sync the actual device before the Stream client is created.
    var currentAudioDevice: CallAudioDevice? {
        guard let output = AVAudioSession.sharedInstance().currentRoute.outputs.first else {
            return nil
        }
        return audioDeviceType(for: output.portType)
    }

    /// Observes system route changes and syncs the audio device type used by the page.
    func startObservingAudioRoute() {
        // A media instance that was directly reset must not register the observer again; a repeated request reuses the existing observer.
        guard !isClosed, audioRouteObserver == nil else {
            return
        }
        audioRouteObserver = NotificationCenter.default.addObserver(
            forName: AVAudioSession.routeChangeNotification,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            guard let rawValue = notification.userInfo?[AVAudioSessionRouteChangeReasonKey] as? UInt, let reason = AVAudioSession.RouteChangeReason(rawValue: rawValue) else {
                return
            }
            // Read the actual route only when the user overrides the output or a physical device changes, consistent with Stream's hardware route check.
            // Internal reconfiguration such as category and route configuration briefly reports the default route, which must not override the page's target state.
            switch reason {
            case .override, .wakeFromSleep, .newDeviceAvailable, .oldDeviceUnavailable:
                break
            default:
                return
            }
            Task { @MainActor [weak self] in
                // The SDK applies the initial route first when joining, and must not override the user's new selection made in the meantime.
                // Physical device changes such as headphones connecting or disconnecting are still synced normally.
                guard reason != .override || self?.isJoined == true else {
                    return
                }
                self?.syncCurrentAudioOutput()
            }
        }
    }

    /// Stops observing system routes.
    func stopObservingAudioRoute() {
        guard let audioRouteObserver else {
            return
        }
        NotificationCenter.default.removeObserver(audioRouteObserver)
        self.audioRouteObserver = nil
    }

    /// Maps the current system output to the device type compatible with the page layer.
    func syncCurrentAudioOutput() {
        guard !isClosed, let currentAudioDevice else {
            return
        }
        delegate?.streamCallMediaController(self, audioDeviceDidChange: currentAudioDevice)
    }

    // MARK: - Stream Settings

    /// Builds the Stream join settings.
    func makeCallSettings(from settings: CallMediaSettings) -> CallSettings {
        let position: CameraPosition = settings.cameraPosition == .front ? .front : .back
        return CallSettings(
            audioOn: settings.microphoneEnabled,
            videoOn: settings.cameraEnabled,
            speakerOn: settings.audioDevice == .speakerphone,
            audioOutputOn: true,
            cameraPosition: position
        )
    }

    /// Converts an AVAudioSession port type to the device enum used by the call page.
    private func audioDeviceType(for portType: AVAudioSession.Port) -> CallAudioDevice {
        switch portType {
        case .builtInSpeaker:
            return .speakerphone
        case .builtInReceiver:
            return .earpiece
        case .bluetoothA2DP, .bluetoothLE, .bluetoothHFP:
            return .bluetooth
        default:
            return .wired
        }
    }
}
