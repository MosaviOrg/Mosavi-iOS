//
//  CallRecoveryAwakenTask.swift
//  MOSS
//

import MossNostrKit

/// After the newest events are processed, compensate active calls; once done the queue continues pulling chat messages.
final class CallRecoveryAwakenTask: AwakenTaskProtocol {
    /// Task name used in queue logs.
    let name: AwakenTaskName = .CallRecoveryAwakenTask

    /// Call recovery reads the current account through the Facade at call time, so this task does not need to hold an account dependency.
    init(keyPair _: KeyPair) {}

    /// Waits for one recovery request and snapshot application, following the cancellation state of the current AwakenTasks task.
    func runTask() async -> Any? {
        // Wait for recovery to finish through the registered protocol instance, so the queue does not depend on a concrete call service type.
        await ChatCallServiceInstance.recoverActiveCalls()
        return nil
    }
}
