//
//  CallSessionController+Controls.swift
//  MOSS
//

import Foundation

extension CallSessionController {
    // MARK: - User Actions

    /// Updates the microphone selection.
    func setMicrophoneEnabled(_ enabled: Bool) {
        guard let current = runtime, isCurrent(current) else {
            return
        }
        current.context.mediaSettings.microphoneEnabled = enabled
        presentMediaSettings(current)
        syncSystemCallMuted(current)

        // While the caller waits for the other party to join, the Stream microphone stays off.
        guard !current.context.shouldKeepMicrophoneOffUntilConnected else {
            return
        }
        syncInputSettings(current)
    }

    /// A voice call can also turn on the camera; permissions are checked in one place before enabling.
    func setCameraEnabled(_ enabled: Bool) {
        guard let current = runtime, isCurrent(current) else {
            return
        }
        current.cameraPermissionTask?.cancel()
        current.cameraPermissionTask = nil
        guard enabled else {
            updateCameraEnabled(false, current: current)
            return
        }
        current.cameraPermissionTask = Task { [weak self, weak current] in
            guard let self, let current else {
                return
            }
            let granted = await current.media.requestCameraPermission()
            guard isCurrent(current), !Task.isCancelled else {
                return
            }
            current.cameraPermissionTask = nil
            updateCameraEnabled(granted, current: current)
        }
    }

    /// Switches the camera orientation, without requesting extra permissions.
    func switchCameraPosition() {
        guard let current = runtime, isCurrent(current) else {
            return
        }
        let position = current.context.mediaSettings.cameraPosition
        current.context.mediaSettings.cameraPosition = position == .front ? .back : .front
        presentMediaSettings(current)
        syncInputSettings(current)
    }

    /// Switches between earpiece and speaker, and saves the user's final choice.
    func toggleBuiltInAudioDevice() {
        guard let current = runtime, isCurrent(current) else {
            return
        }
        let selectedDevice = current.context.mediaSettings.audioDevice
        let targetDevice: CallAudioDevice = selectedDevice == .speakerphone ? .earpiece : .speakerphone
        current.context.mediaSettings.audioDevice = targetDevice
        presentMediaSettings(current)
        // Before joining, only switch the ringtone output; the latest selection is synced after SDK join returns.
        guard current.media.isJoined else {
            ringtonePlayer.setAudioDevice(targetDevice)
            return
        }
        // After joining, the SDK manages the shared audio session, to avoid the ringtone player modifying input and output routes at the same time.
        Task { [weak self, weak current] in
            guard let self, let current, isCurrent(current) else {
                return
            }
            await current.media.setAudioDevice(targetDevice)
        }
    }

    // MARK: - Ringtone Output

    /// Both voice and video keep an external device; with none, only video defaults to speaker.
    func prepareRingtoneAudioOutput(_ current: CallSessionRuntime) {
        // Before joining, the actual route no longer overrides the user's selection, so record the existing external device before the ringtone starts.
        if let audioDevice = current.media.currentAudioDevice,
           audioDevice == .bluetooth || audioDevice == .wired {
            current.context.mediaSettings.audioDevice = audioDevice
        } else if current.context.isVideo {
            current.context.mediaSettings.audioDevice = .speakerphone
        }
    }

    // MARK: - Stream Sync

    /// After joining, submits the latest microphone and camera selections to Stream.
    func syncInputSettings(_ current: CallSessionRuntime) {
        Task { [weak self, weak current] in
            guard let self, let current, isCurrent(current),
                  current.context.localPhase.allowsMediaControl else {
                return
            }
            let settings = current.context.mediaSettingsForStream
            do {
                try await current.media.updateInputs(settings)
            } catch {
                guard isCurrent(current) else {
                    return
                }
                CallELog("CallSessionController input update failed: \(error)")
            }
        }
    }

    /// After this device joins, syncs the camera settings again; the microphone stays off during the waiting phase.
    func syncCameraSettings(_ current: CallSessionRuntime) {
        Task { [weak self, weak current] in
            guard let self, let current, isCurrent(current),
                  current.context.localPhase == .waitingRemote else {
                return
            }
            let settings = current.context.mediaSettings
            do {
                try await current.media.updateCamera(settings)
            } catch {
                guard isCurrent(current) else {
                    return
                }
                CallELog("CallSessionController camera update failed: \(error)")
            }
        }
    }

    /// Saves the camera selection; if already joined, syncs it to Stream.
    private func updateCameraEnabled(_ enabled: Bool, current: CallSessionRuntime) {
        current.context.mediaSettings.cameraEnabled = enabled
        presentMediaSettings(current)
        syncInputSettings(current)
    }

    // MARK: - Page Sync

    /// Refreshes the current page with the single media settings.
    func presentMediaSettings(_ current: CallSessionRuntime) {
        current.presenter.updateMediaControls(current.context.mediaSettings)
        refreshPresentation(current)
    }
}
