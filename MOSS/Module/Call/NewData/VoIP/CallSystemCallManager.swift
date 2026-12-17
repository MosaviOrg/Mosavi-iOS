//
//  CallSystemCallManager.swift
//  MOSS
//

import AVFoundation
import CallKit
import UIKit

/// Manages CallKit incoming call, answer, hang-up and mute sync.
@MainActor
final class CallSystemCallManager: NSObject {
    /// The Session controller corresponding to system events.
    weak var delegate: CallSystemCallManagerDelegate?
    /// Submits the transaction that turns an in-App answer into a system answer.
    let callController = CXCallController()
    /// The only system call Provider used by the current account.
    let provider: CXProvider
    /// Whether CallKit has activated the shared audio session.
    var isAudioActive = false
    /// Stores the lifecycle state of each system report, keyed by the CallKit call UUID.
    var calls: [UUID: Record] = [:]

    /// Report, answer and end records of one system call; does not store media credentials.
    struct Record {
        /// Used to discard late results of an earlier report for the same UUID.
        let registrationID = UUID()
        /// The system has not yet called back the first report result.
        var isReporting = true
        /// This device's HTTP answer has succeeded.
        var isAnswered = false
        /// The system answer Action has completed, and mute state sync can begin.
        var hasCompletedSystemAnswer = false
        /// The system answer transaction submitted by the App and not yet executed; when non-nil it is not submitted again.
        var requestedAnswerActionID: UUID?
        /// The system Action waiting for the HTTP answer result.
        var answerAction: CXAnswerCallAction?
        /// The first end reason received before the report completes.
        var endReason: CXCallEndedReason?
        /// The caller waiting to continue joining after system audio activation.
        var audioWaiters: [CheckedContinuation<Bool, Never>] = []
        /// Mute confirmation, target and transaction state of the current system call.
        var mute = MuteState()
    }

    /// Mute state is independent of the media configuration; only keeps sync info for the current system call.
    struct MuteState {
        /// The value corresponding to the most recently completed system mute Action.
        var confirmedValue = false
        /// The latest mute value currently chosen by the App, waiting to be synced to the system.
        var desiredValue = false
        /// Only one App mute request is submitted at a time for the same call.
        var pendingAction: CXSetMutedCallAction?
    }

    /// Reuses the old call icon and ringtone; the system media session is kept until it truly ends.
    override init() {
        let configuration = CXProviderConfiguration()
        configuration.ringtoneSound = "call_ringing.m4r"
        configuration.iconTemplateImageData = UIImage(resource: .callkitLogo40).pngData()
        configuration.maximumCallGroups = 1
        configuration.maximumCallsPerCallGroup = 1
        configuration.includesCallsInRecents = false
        // The system video declaration keeps the business configuration; in-App video is managed by Stream.
        configuration.supportsVideo = false
        configuration.supportedHandleTypes = [.generic]
        provider = CXProvider(configuration: configuration)
        super.init()
        provider.setDelegate(self, queue: .main)
    }

    deinit {
        provider.invalidate()
        for record in calls.values {
            record.answerAction?.fail()
            record.audioWaiters.forEach { $0.resume(returning: false) }
        }
    }

    /// Only a still-valid system record allows the Session to bind and wait for audio.
    func hasActiveCall(callID: String) -> Bool {
        guard let uuid = UUID(uuidString: callID), let record = calls[uuid] else {
            return false
        }
        return record.endReason == nil
    }
}
