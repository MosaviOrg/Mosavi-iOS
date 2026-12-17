//
//  AwakenTasksManager+AppStatusListener.swift
//  MOSS
//

import Foundation
import MossClientCore

extension AwakenTasksManager: AppStatusListenerDelegate {
    // MARK: - App Status delegate
    func appDidBecomeActive() {
        // do nothing; Gateway connection recovery is handled by the current GatewayEnvironment.
    }

    func appWillResignActive() {
        // do nothing
    }

    func appDidEnterBackground() {
        // Sync groupKey when the app enters the background.
        _ = extensionGroupKeyTask?.runTask()
    }
}
