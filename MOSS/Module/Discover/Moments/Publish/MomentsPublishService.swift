//
//  MomentsPublishService.swift
//  MOSS
//

import MossClientNet

import MossKit
import MossNostrKit

enum PublishEnterFrom {
    case square     // case square     // Discover square
    case user       // case user       // User profile
}

class MomentsPublishService {

    let keyPair: KeyPair
    let publishQueue: MomentsPublishQueue
    let apiService: MossApiService
    let publishStore: MomentsPublishStoreActor
    init(keyPair: KeyPair) {
        self.keyPair = keyPair
        self.publishQueue = MomentsPublishQueue()
        self.apiService = MossApiService(keyPair: keyPair)
        self.publishStore = MomentsPublishStoreActor()
    }

    static var topNav: UINavigationController? {
        Responder.topNavigationController
    }

    var topNav: UINavigationController? {
        Responder.topNavigationController
    }

    var publishEnterFrom: PublishEnterFrom?
    var publishInitDraft: MomentsDraftModel?
    var publishFromVC: UIViewController?
}
