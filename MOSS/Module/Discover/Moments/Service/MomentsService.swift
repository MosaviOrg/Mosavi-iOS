//
//  MomentsService.swift
//  MOSS
//

import MossClientNet

import MossKit
import MossNostrKit

var momentsService: MomentsService? {
    return MomentsServiceInstance as? MomentsService
}

var momentsPublishService: MomentsPublishService? {
    return momentsService?.publishService
}

class MomentsService: MSService {
    var topNav: UINavigationController? {
        return Responder.topNavigationController
    }

    private(set) var apiService: MossApiService?
    private(set) var publishService: MomentsPublishService?
    private(set) var userManager: MomentsUserManager?
    private(set) var subscriber: MomentsSubscriber?

    func clear() {
        Self.squareVC = nil
        apiService = nil
        publishService?.end()
        publishService = nil
        userManager = nil
        subscriber = nil
    }

    func build(keyPair: KeyPair) {
        apiService = MossApiService(keyPair: keyPair)
        let publishService = MomentsPublishService(keyPair: keyPair)
        publishService.start()
        self.publishService = publishService
        userManager = MomentsUserManager()
        subscriber = MomentsSubscriber()
        addObserver()
    }
}
