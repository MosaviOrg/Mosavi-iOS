//
//  GroupHelperTask.swift
//  MOSS
//

import MossClientNet

import MossNostrKit

class GroupHelperTask {

    let userKeyPair: KeyPair
    let apiService: MossApiService
    let dbCoordinator: GroupChatDBCoordinator
    let requestId: String

    init(userKeyPair: KeyPair, requestId: String = UUID().uuidString) {
        self.userKeyPair = userKeyPair
        self.requestId = requestId
        self.apiService = MossApiService(keyPair: userKeyPair)
        self.dbCoordinator = GroupChatDBCoordinator(keyPair: userKeyPair)
    }

    func execute() async throws {}

    func prepareTask() {}

    func finishTask() {}
}
