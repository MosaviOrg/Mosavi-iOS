//
//  StreamCallMediaController.swift
//  MOSS
//

import MossClientUI
import Combine
import Foundation
import StreamVideo
import UIKit

/// Manages the Stream Video client for a single NewData call; not reused after cleanup.
@MainActor
final class StreamCallMediaController {
    /// Notifies the Session of join/leave, member, video source and audio output changes.
    weak var delegate: (any StreamCallMediaControllerDelegate)?
    /// Whether this device has finished joining the Stream call.
    private(set) var isJoined = false

    // These states are maintained jointly by the lifecycle, media and audio extensions, and are for internal use within the NewData call module only.
    /// Stream client exclusive to this Runtime; kept until leave wrap-up completes or the Controller is released.
    var streamVideo: StreamVideo?
    /// Stream Call for the current business credentials.
    var call: Call?
    /// Remote participants already provided to the Session, keyed by sessionId to separate multiple joins by the same user.
    var participants: [String: StreamCallParticipant] = [:]
    /// Call state subscriptions, cancelled together on cleanup to avoid callbacks into an old Runtime.
    var cancellables: Set<AnyCancellable> = []
    /// Observes system audio route changes.
    var audioRouteObserver: NSObjectProtocol?
    /// Observes the SDK's leave-completed notification for the current Call.
    var callEndedObserver: NSObjectProtocol?
    /// Marks that an active or passive leave has started, to avoid calling the SDK repeatedly.
    var isLeaving = false
    /// Marks that leave wrap-up has started, to avoid disconnecting the client and calling back the Session repeatedly.
    var hasStartedLeaveCompletion = false
    /// Marks that the client has finished disconnecting, used to resolve the race between an end request and an SDK passive leave.
    var hasCompletedLeave = false
    /// The current Stream Call has not finished leaving; before releasing the Runtime, wait for media to complete leave.
    var requiresLeaveCompletion: Bool {
        call != nil && !hasCompletedLeave
    }
    /// After cleanup, all async results and subscriptions must be ignored.
    var isClosed = false
    /// Network quality is handled only after connecting, to avoid showing prompts while waiting.
    var monitorsNetworkQuality = false
    /// This device's last network state, to avoid duplicate prompts.
    var localNetworkIsPoor = false
    /// The DM peer's last network state, to avoid duplicate prompts.
    var remoteNetworkIsPoor = false

    // MARK: - Permissions

    /// Checks microphone permission, then camera permission as well depending on the call type.
    func requestCallPermission(requiresCamera: Bool) async -> Bool {
        guard !isClosed, !Task.isCancelled else {
            return false
        }
        let microphoneGranted: Bool = await withCheckedContinuation { continuation in
            MediaAuthManager.checkRecordPermission(completion: { granted in
                if granted {
                    continuation.resume(returning: true)
                }
            }, noAuthCompletion: {
                continuation.resume(returning: false)
            })
        }
        guard microphoneGranted, !isClosed, !Task.isCancelled, requiresCamera else {
            return microphoneGranted
        }
        return await requestCameraPermission()
    }

    /// Requests camera permission separately, used when enabling the camera during a call.
    func requestCameraPermission() async -> Bool {
        await withCheckedContinuation { continuation in
            MediaAuthManager.checkCameraPermission { granted in
                continuation.resume(returning: granted)
            }
        }
    }

    // MARK: - Joining

    /// Joins the existing Stream call using the mediaConfig and token returned by the business service and this device's pubkey.
    /// Both the initial settings and the output after joining read the Session's current configuration, preserving user actions made during joining.
    func join(
        credential: CallCredential,
        localUserID: String,
        settings: () -> CallMediaSettings
    ) async throws {
        guard !isClosed, !Task.isCancelled, streamVideo == nil, call == nil else {
            throw StreamCallMediaControllerError.invalidCallState
        }
        let streamConfiguration = credential.streamConfig
        // The backend currently has no token renewal API. When the SDK requests a refresh, return an explicit error; logs must not contain the token.
        let tokenProvider: UserTokenProvider = { completion in
            CallELog("StreamCallMediaController token refresh requested but unsupported")
            completion(.failure(StreamCallMediaControllerError.tokenRefreshUnsupported))
        }
        let client = StreamVideo(
            apiKey: streamConfiguration.apiKey,
            user: User(id: localUserID),
            token: UserToken(rawValue: credential.token),
            tokenProvider: tokenProvider
        )
        // This snapshot is only used to create and join the SDK Call; the output after joining reads the latest selection separately.
        let initialSettings = settings()
        let callSettings = makeCallSettings(from: initialSettings)
        let streamCall = client.call(
            callType: streamConfiguration.callType,
            callId: streamConfiguration.callID,
            callSettings: callSettings
        )
        streamVideo = client
        call = streamCall
        subscribe(to: streamCall)
        // When this device goes offline, allow the SDK to try recovering for 30 seconds; after timeout the existing callEnded flow cleans up the call.
        streamCall.setDisconnectionTimeout(30)

        do {
            CallILog(
                "StreamCallMediaController joining Stream call, callID: \(credential.callID), " +
                    "streamCID: \(streamCall.cId), microphoneEnabled: \(initialSettings.microphoneEnabled), " +
                    "cameraEnabled: \(initialSettings.cameraEnabled), audioOutputOn: \(callSettings.audioOutputOn)"
            )
            try await streamCall.join(create: false, callSettings: callSettings)
            guard owns(streamCall), !Task.isCancelled else {
                throw CancellationError()
            }
            // After SDK join returns, sync the current output selection again, so the initial settings do not override user actions made during joining.
            await setAudioDevice(settings().audioDevice)
            // Switching output also yields execution; after hang-up or cancellation, joined must not be published.
            guard owns(streamCall), !Task.isCancelled else {
                throw CancellationError()
            }
            // The system route may not be stable when the output setting returns; the page is later calibrated through route notifications.
            isJoined = true
            // Keep proximity sensing enabled during the call and let the system handle screen-off when held to the ear.
            UIDevice.current.isProximityMonitoringEnabled = true
            delegate?.streamCallMediaControllerDidJoin(self)
            guard owns(streamCall) else {
                return
            }
            refreshJoinedParticipants()
            CallILog(
                "StreamCallMediaController joined Stream call, callID: \(credential.callID), " +
                    "participantCount: \(streamCall.state.participants.count)"
            )
        } catch {
            CallELog("StreamCallMediaController failed to join Stream call, callID: \(credential.callID), error: \(error)")
            await disconnectCurrentClient()
            throw error
        }
    }

    // MARK: - Shared Utilities

    /// Determines whether a callback still belongs to the Stream Call of the current Runtime.
    func owns(_ call: Call) -> Bool {
        !isClosed && self.call === call
    }

    /// Clears member, network and local joined state without changing SDK object references.
    func resetMediaState() {
        isJoined = false
        participants.removeAll()
        stopNetworkQualityMonitoring()
    }
}
