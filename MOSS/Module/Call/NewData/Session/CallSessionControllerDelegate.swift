//
//  CallSessionControllerDelegate.swift
//  MOSS
//

import Foundation

/// Receives local call session state changes.
@MainActor
protocol CallSessionControllerDelegate: AnyObject {
    /// After the local phase changes, syncs the external call state and its previous value.
    func callSessionController(
        _ controller: CallSessionController,
        didChangeStatusFrom oldStatus: CallStatus,
        to newStatus: CallStatus
    )
    /// This device's group join state or media members changed, independent of CallStatus changes.
    func callSessionControllerDidChangeGroupPresentation(_ controller: CallSessionController)
}
