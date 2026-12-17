//
//  CallDeadlineScheduler.swift
//  MOSS
//

import Foundation

/// Fires a callback once at an absolute deadline.
@MainActor
final class CallDeadlineScheduler {
    /// Timeout types that need to be checked locally.
    enum Kind: Hashable, Sendable {
        /// Incoming call invitation deadline shared by DM and group.
        case ring
        /// This device's join deadline.
        case join
        /// Ringback deadline for waiting for other users to actually join after the caller joins on this device.
        case outgoingRing
    }

    /// Marks the call the timer belongs to, to avoid wrongly using an old timer after a redial.
    struct Key: Hashable, Sendable {
        let localSessionID: UUID
        let callID: String
        let kind: Kind
    }

    /// Records the timer identifier and fired state, ignoring cancelled or duplicate callbacks.
    private struct Entry {
        let registrationID: UUID
        let deadlineAt: Int64
        let timer: Timer
        var hasFired = false
    }

    /// Timers already set; the record is kept after firing, to avoid firing again.
    private var entries: [Key: Entry] = [:]

    /// Timers are created by the Session on demand.
    init() {
    }

    deinit {
        for entry in entries.values {
            entry.timer.invalidate()
        }
    }

    /// Determines whether a millisecond timestamp has expired.
    static func hasExpired(_ deadlineAt: Int64) -> Bool {
        Date(timeIntervalSince1970: TimeInterval(deadlineAt) / 1000) <= Date()
    }

    /// Sets a deadline; if already expired, calls back immediately, and the same deadline of the same timer does not fire repeatedly.
    func schedule(
        _ key: Key,
        deadlineAt: Int64,
        onExpire: @escaping @MainActor @Sendable () -> Void
    ) {
        guard entries[key]?.deadlineAt != deadlineAt else {
            return
        }
        cancel(key)

        let registrationID = UUID()
        let fireDate = Date(timeIntervalSince1970: TimeInterval(deadlineAt) / 1000)
        let timer = Timer(fire: fireDate, interval: 0, repeats: false) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.fire(key, registrationID: registrationID, onExpire: onExpire)
            }
        }
        entries[key] = Entry(registrationID: registrationID, deadlineAt: deadlineAt, timer: timer)
        if Self.hasExpired(deadlineAt) {
            fire(key, registrationID: registrationID, onExpire: onExpire)
        } else {
            // common modes ensure waiting can still be stopped on time while scrolling or dragging the floating window.
            RunLoop.main.add(timer, forMode: .common)
        }
    }

    /// Cancels the timer; callbacks already queued on the main thread are also ignored.
    func cancel(_ key: Key) {
        entries.removeValue(forKey: key)?.timer.invalidate()
    }

    /// Clears all deadlines and fired records when the session ends or is replaced.
    func cancelAll() {
        for entry in entries.values {
            entry.timer.invalidate()
        }
        entries.removeAll()
    }

    /// Marks as fired first, then notifies the Session, to avoid repeated execution within the callback.
    private func fire(
        _ key: Key,
        registrationID: UUID,
        onExpire: @MainActor () -> Void
    ) {
        guard var entry = entries[key],
              entry.registrationID == registrationID,
              entry.hasFired == false else {
            return
        }
        entry.hasFired = true
        entry.timer.invalidate()
        entries[key] = entry
        CallILog(
            "CallDeadlineScheduler fired, callID: \(key.callID), kind: \(key.kind), " +
                "deadlineAt: \(entry.deadlineAt)"
        )
        onExpire()
    }
}
