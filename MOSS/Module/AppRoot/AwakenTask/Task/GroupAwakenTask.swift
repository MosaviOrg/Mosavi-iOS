//
//  GroupAwakenTask.swift
//  MOSS
//

import MossNostrKit

class GroupAwakenTask: AwakenTaskProtocol {
    var name: AwakenTaskName = .GroupTask

    let keyPair: KeyPair
    required init(keyPair: KeyPair) {
        self.keyPair = keyPair
    }

    func runTask() async -> Any? {
        do {
            try await ChatServiceInstance()?.runGroupAwakenTask()
            return nil
        } catch {
            APPELog("GroupAwakenTask runTask error: \(error)")
            return nil
        }
    }
}
