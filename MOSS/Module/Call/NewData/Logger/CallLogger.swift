//
//  CallLogger.swift
//  MOSS
//

import Foundation
import MossClientCore

/// Logs key call flow events.
func CallILog(_ message: String) {
    MSLogger.info(message, category: .call)
}

/// Logs call details intended only for development troubleshooting.
func CallDLog(_ message: String) {
    MSLogger.debug(message, category: .call)
}

/// Logs call errors.
func CallELog(_ message: String) {
    MSLogger.error(message, category: .call)
}
