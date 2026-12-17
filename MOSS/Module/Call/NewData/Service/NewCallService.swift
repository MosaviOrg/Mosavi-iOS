//
//  NewCallService.swift
//  MOSS
//

import Foundation
import MossClientNet
import MossKit

/// The App's call entry point: manages the account, receives signaling and updates snapshots, then hands the flow to SessionController.
/// For the reading order of dial/answer/end see NewData/README.md; this class does not directly control Stream join/leave.
@MainActor
final class NewCallService: MSService, @preconcurrency ChatCallServiceProtocol {
    /// The new call service instance currently registered with ServiceCenter.
    static var shared: NewCallService? {
        ChatCallServiceInstance as? NewCallService
    }

    /// Derives the pubkey from the current account Controller; no Controller means the call service has not been configured with an account.
    var currentPubkey: String? { sessionController?.localPubkey }
    /// Derives the call state from the current account Controller; no Controller means there is currently no call.
    var status: CallStatus { sessionController?.status ?? .free }
    /// WebSocket call event entry.
    lazy var eventSubscriber: CallEventSubscriber = {
        let eventSubscriber = CallEventSubscriber()
        eventSubscriber.delegate = self
        return eventSubscriber
    }()
    /// Manages dial, answer and end flows of the current account; no session controller is created when no account is configured.
    var sessionController: CallSessionController?

    /// Satisfies ServiceCenter's nonisolated initialization requirement; call components are assembled synchronously on first MainActor access.
    nonisolated required init() {
        super.init()
    }

    /// Forwards state changes confirmed by the Controller, continuing to send the project's existing state notifications.
    private func publishStatusChange(from oldStatus: CallStatus, to newStatus: CallStatus) {
        let userInfo: [AnyHashable: Any] = [
            CallStatusDidChangedOldStatusKey: oldStatus,
            CallStatusDidChangedNewStatusKey: newStatus
        ]
        NotificationCenter.default.post(name: .CallStatusDidChanged, object: nil, userInfo: userInfo)
        CallILog("NewCallService status changed from \(oldStatus.rawValue) to \(newStatus.rawValue)")
    }
}

extension NewCallService: CallSessionControllerDelegate {
    /// Syncs the Session's call state to the existing service interface.
    func callSessionController(
        _: CallSessionController,
        didChangeStatusFrom oldStatus: CallStatus,
        to newStatus: CallStatus
    ) {
        publishStatusChange(from: oldStatus, to: newStatus)
    }

    /// For a group initiator, waitingRemote and a member's joined also need to refresh the chat icon.
    func callSessionControllerDidChangeGroupPresentation(_: CallSessionController) {
        NotificationCenter.default.post(name: .GroupCallDidUpdated, object: nil)
    }
}
