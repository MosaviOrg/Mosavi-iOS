//
//  StreamCallMediaControllerError.swift
//  MOSS
//

import Foundation

/// Errors returned by StreamCallMediaController when configuration or call order is invalid.
enum StreamCallMediaControllerError: LocalizedError {
    /// The current Stream state does not allow this operation.
    case invalidCallState
    /// The server does not yet provide a Stream token renewal API.
    case tokenRefreshUnsupported

    /// Returns an error description that upper layers can log or display.
    var errorDescription: String? {
        switch self {
        case .invalidCallState:
            return "Current Stream call state does not allow this operation"
        case .tokenRefreshUnsupported:
            return "Stream Video token refresh is not supported"
        }
    }
}
