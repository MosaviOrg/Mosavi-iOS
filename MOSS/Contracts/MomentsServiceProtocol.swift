//
//  MomentsServiceProtocol.swift
//  MOSS
//

import MossClientDB
import MossKit
import MossNostrKit

protocol MomentsServiceProtocol: MSServiceProtocol {

    /// configure key pair for moments service
    /// - Parameters:
    /// - old: Old account key pair, can be nil
    /// - new: New account key pair, can be nil
    func configService(old: KeyPair?, new: KeyPair?)

    /// Push moments square page
    func pushSquarePage()

    /// Push user moments page
    func pushUserMomentsPage(pubkey: String)

    /// Fetch moments preview data async
    func fetchMomentsPriview(pubkey: String) async -> [MomentsPostMediaItem]

    /// Get unread interaction data
    func getUnreadInteractionCount() -> Int?
    /// Has new post
    var hasNewPost: Bool { get }
}

var MomentsServiceInstance: MomentsServiceProtocol? {
    return ServiceCenter.shared.getServiceInstance(MomentsServiceProtocol.self)
}
