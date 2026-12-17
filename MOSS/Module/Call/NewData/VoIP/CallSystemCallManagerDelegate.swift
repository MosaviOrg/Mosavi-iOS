//
//  CallSystemCallManagerDelegate.swift
//  MOSS
//

import Foundation

/// Hands system answer, hang-up and mute actions to the Session.
@MainActor
protocol CallSystemCallManagerDelegate: AnyObject {
    /// Starts or continues answering; returns false when the current call is invalid.
    func systemCallDidRequestAnswer(callID: String) -> Bool
    /// System decline, hang-up, Action timeout or Provider reset.
    func systemCallDidRequestEnd(callID: String)
    /// The system incoming call report failed; only cleans up the corresponding local incoming call.
    func systemCallDidFailToReport(callID: String)
    /// Syncs the system mute action to the current joined session.
    func systemCallDidSetMuted(callID: String, isMuted: Bool) -> Bool
}
