//
//  ChatCallServiceProtocol.swift
//  MOSS
//

import Foundation
import MossKit
import MossNostrKit

extension Notification.Name {
    /// Group call info did updated notification
    static var GroupCallDidUpdated: Notification.Name {
        return Notification.Name("GroupCallDidUpdated")
    }

    /// Call status did change notification
    /// - UserInfo contains CallStatusDidChangedOldStatusKey and CallStatusDidChangedNewStatusKey
    static var CallStatusDidChanged: Notification.Name {
        return Notification.Name("CallStatusDidChanged")
    }
}

let CallStatusDidChangedOldStatusKey = "call_status_did_changed_old_status_key"
let CallStatusDidChangedNewStatusKey = "call_status_did_changed_new_status_key"

enum CallStatus: String {
    /// Not waiting or in a call
    case free
    /// Waiting
    case waiting
    /// In a call
    case calling
}

struct GroupCallInfo: Decodable, Equatable {
    enum Status: String, Decodable {
        case pending
        case calling
    }

    let pubkey: String
    let status: Status
}

/// Key is chatId, value is calling member pubkey list
typealias GroupCallInfoData = [String: [GroupCallInfo]]

protocol ChatCallServiceProtocol: MSServiceProtocol {

    /// Configure call service
    /// - Parameters:
    ///  - keyPair: user keyPair, set nil if user not login
    ///  - deviceID: user deviceID, get from app anonymous ID
    func configureCallService(keyPair: KeyPair?, deviceID: String)

    /// Restores active calls for the current account at call time, waiting for requests and snapshot application to finish before continuing the queue.
    @MainActor func recoverActiveCalls() async

    /// Start DM call
    /// - Parameters:
    ///   - pubkey: caller pubkey
    ///   - isVideo: call is video or voice
    func startDMCall(pubkey: String, isVideo: Bool)

    /// Check current user is calling or not
    func checkInCalling() -> Bool

    /// When a local call session exists, hangs up through the unified active end-call flow.
    func endCurrentCall()

    /// Start group call
    /// - Parameters:
    ///   - chatId: group id
    ///   - list: group call start with user pubkey list
    func startGroupCall(chatId: String, list: [String])

    /// Join group call
    /// - Parameter chatId: group id
    func joinGroupCall(chatId: String)

    /// Handles a VoIP push; when reporting is required, it is done in the CallKit callback, otherwise completion is called directly.
    /// - Parameters:
    ///   - dictionaryPayload: Push payload
    ///   - completion: PushKit completion handler
    func receiveIncomingPush(dictionaryPayload: [AnyHashable: Any], completion: @escaping () -> Void)

    /// Current call state, used to decide whether shared device resources are still in use by a call.
    var status: CallStatus { get }

    /// Return current group call data
    var currentGroupCallData: GroupCallInfoData { get }
}

var ChatCallServiceInstance: ChatCallServiceProtocol {
    return ServiceCenter.shared.getServiceInstance(ChatCallServiceProtocol.self)!
}
