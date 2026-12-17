//
//  CallOutgoingFailure.swift
//  MOSS
//

import Foundation
import MossClientNet

/// Business reason for a DM caller entering the failure page; provides error identification and display text.
enum CallOutgoingFailureReason {
    /// Error returned by the create-call API; a non-empty server message is still shown, and other errors use the generic text.
    case api(Error)
    /// Media connection or server call state failure.
    case generic
    /// The peer explicitly declined this call.
    case declined
    /// The peer never answered; judged as a timeout by the server's terminal state or the caller ringback deadline.
    case timeout

    /// Determines whether the unified failure reason is a business error to be handled by the fixed version-incompatible dialog.
    /// - Returns: Whether it matches 8615 or 8616; the dialog text is provided by the client's localization key.
    var isVersionIncompatible: Bool {
        guard case .api(let error) = self,
              let responseCode = error.mossApiCode else {
            return false
        }
        // DMs and groups both accept the two version-incompatible error codes the server may return, but the response msg is not consumed.
        switch responseCode {
        case .calleeVersionIncompatible, .inviteesVersionIncompatible:
            return true
        default:
            return false
        }
    }

    /// Centralizes mapping of DM caller failure reasons to failure page text.
    var message: String {
        switch self {
        case .generic:
            return "call_failed_generic_title".localized
        case .declined:
            return "call_failed_declined_title".localized
        case .timeout:
            return "call_timeout_retry_tip".localized
        case .api(let error):
            return apiFailureMessage(error)
        }
    }

    /// Extracts the non-empty msg of the API; network, parsing and other errors all use the call-failed text.
    private func apiFailureMessage(_ error: Error) -> String {
        var message: String?
        if let apiError = error as? ApiServiceError {
            switch apiError {
            case .requestError(_, let msg): message = msg
            case .systemUpdateError(let msg): message = msg
            default: break
            }
        }
        // Only the trimmed result is used to judge blank; non-empty content is kept as in the response, including original line breaks.
        if let message, !message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return message
        }
        // Use the unified text to avoid exposing network layer or server internal errors directly to the user.
        return "call_failed_generic_title".localized
    }
}

/// After a DM caller failure, keep only the data needed for display and Recall; account ownership is guaranteed by the Controller holding it.
struct CallOutgoingFailure {
    /// Each failure has its own identifier, preventing buttons on an old page from acting on the next failure or call.
    let id = UUID()
    /// Create parameters rebuilt from the failed session; Recall keeps the peer and the initial media type.
    let params: CreateCallParams
    /// Display text mapped from the failure reason.
    let message: String
    /// Associated with the new Runtime only during the pre-checks, so closing the failure page can precisely cancel this redial.
    var retrySessionID: UUID?
}
