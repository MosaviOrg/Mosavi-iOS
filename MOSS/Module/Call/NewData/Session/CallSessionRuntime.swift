//
//  CallSessionRuntime.swift
//  MOSS
//

import Foundation

/// Holds the state, resources and tasks to be cancelled together for a single call.
@MainActor
final class CallSessionRuntime {
    // MARK: - Data and Resources of This Call

    /// This device's call data; phase changes are notified by the Controller, while audio/video settings and invitations can be updated directly.
    var context: CallSessionContext
    /// The Stream media controller exclusive to this Runtime.
    let media = StreamCallMediaController()
    /// The page manager of this call.
    let presenter: any CallSessionPresenting
    /// Stores the Stream in-room members and the server display list separately.
    var members = CallRoomMembers()
    /// This device's Stream video source for this call.
    var localVideoSource: StreamCallVideoSource?
    /// The caller ringback absolute deadline returned by the create-call API, kept until this device completes Stream joined and then registers the timer.
    var outgoingRingDeadlineAt: Int64?

    // MARK: - Async Tasks

    /// The current create or answer task.
    var connectionTask: Task<Void, Never>?
    /// Incoming call permission handling is initiated only once.
    var permissionTask: Task<Void, Never>?
    /// The current camera enable request; when the camera is turned off, a late permission result is cancelled.
    var cameraPermissionTask: Task<Void, Never>?
    /// The current group invitation task; no duplicate invitations before it completes.
    var inviteTask: Task<Void, Never>?
    /// The task reporting that this device has joined.
    var reportTask: Task<Void, Never>?

    /// Binds the state of this session and the independent page.
    init(context: CallSessionContext, presenter: any CallSessionPresenting) {
        self.context = context
        self.presenter = presenter
    }

    /// Cancels business tasks without waiting for underlying requests to stop; late results must still be validated against the Runtime by the Controller.
    func cancelOperations() {
        connectionTask?.cancel()
        connectionTask = nil
        permissionTask?.cancel()
        permissionTask = nil
        cameraPermissionTask?.cancel()
        cameraPermissionTask = nil
        inviteTask?.cancel()
        inviteTask = nil
        reportTask?.cancel()
        reportTask = nil
    }
}
