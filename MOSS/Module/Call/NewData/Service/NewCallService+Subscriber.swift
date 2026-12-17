//
//  NewCallService+Subscriber.swift
//  MOSS
//

import Foundation

extension NewCallService: CallEventSubscriberDelegate {
    /// Handles call events: shows prompts, updates the group banner, or updates the current call by version.
    func callEventSubscriber(_: CallEventSubscriber, didReceive event: CallEventResponse) {
        switch event {
        case .incoming(let snapshot, _, _):
            sessionController?.applyIncomingSnapshot(snapshot)
        case .end(let snapshot, _, _):
            sessionController?.closeGroupPresentation(snapshot)
            sessionController?.applyEndSnapshot(snapshot)
        case .groupBanner(let snapshot, _, _):
            sessionController?.handleGroupBanner(snapshot)
        case .toast(let payload, let occurredAt, _):
            guard currentPubkey != nil else {
                return
            }
            CallLocalRecordStore.recordNotJoinedIfNeeded(payload, occurredAt: occurredAt)
            CallToastPresenter.show(payload)
        case .unknown:
            return
        }
        // endReason is unrelated to cmd; it does not wait for business validation or version deduplication, and is shown as-is on every callback.
        if let endReason = event.endReason {
            CallToastPresenter.showEndReason(endReason)
        }
    }
}
