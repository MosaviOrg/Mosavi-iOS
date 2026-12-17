//
//  CallEventSubscriberDelegate.swift
//  MOSS
//

import Foundation

/// Receives downstream call WebSocket events that have already been decoded.
@MainActor
protocol CallEventSubscriberDelegate: AnyObject {
    /// Hands the parsed event to the call service for handling.
    func callEventSubscriber(_ subscriber: CallEventSubscriber, didReceive event: CallEventResponse)
}
