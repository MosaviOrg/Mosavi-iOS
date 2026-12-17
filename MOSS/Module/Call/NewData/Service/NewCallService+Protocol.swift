//
//  NewCallService+Protocol.swift
//  MOSS
//

import MossClientUI
import Foundation
import MossClientNet
import MossNostrKit

extension NewCallService {
    // MARK: - Account Lifecycle

    /// On login, logout or account switch, cleans up the old call and updates the account configuration.
    func configureCallService(keyPair: KeyPair?, deviceID _: String) {
        let newPubkey = keyPair?.publicKeyHex
        guard currentPubkey != newPubkey else {
            return
        }

        eventSubscriber.stop()

        let previousController = sessionController
        // First invalidate the account context and clean up its Session and CallKit records, so callbacks of the old account do not enter new flows.
        previousController?.invalidateAccountContext()
        // After cleanup completes, detach the Service callback, so that even late async tasks of the old account cannot update external state again.
        previousController?.delegate = nil
        sessionController = nil

        guard let keyPair else {
            return
        }

        // The Controller's account dependencies are fixed at creation; later account switches are done by replacing the whole instance.
        let newSessionController = CallSessionController(keyPair: keyPair)
        newSessionController.delegate = self
        sessionController = newSessionController
        eventSubscriber.start()
    }

    // MARK: - App Dial and Join Entry

    /// Hands the DM dial to SessionController, sharing permissions, the create request and the join flow.
    func startDMCall(pubkey: String, isVideo: Bool) {
        sessionController?.startOutgoingDM(pubkey: pubkey, isVideo: isVideo)
    }

    /// Checks whether there is a call, and if so prompts that the current operation is unavailable.
    func checkInCalling() -> Bool {
        if status == .free {
            return false
        }
        MSAlert.callingFeatureBlock()
        return true
    }

    /// Hands the hang-up triggered by the App lifecycle to SessionController; with a callID it sends the end-call API and completes Stream leave and local cleanup.
    func endCurrentCall() {
        sessionController?.endCurrentCall(reason: .userRequested)
    }

    /// Creates a group call carrying the initial invitation list.
    func startGroupCall(chatId: String, list: [String]) {
        sessionController?.startOutgoingGroup(groupID: chatId, invitees: list)
    }

    /// When the group banner is tapped, restores the existing call page or joins that group call.
    func joinGroupCall(chatId: String) {
        guard let sessionController else {
            return
        }
        if sessionController.showJoinedGroupCall(groupID: chatId) {
            return
        }
        // The join API needs a callID, so first get it from the cached snapshot.
        guard let snapshot = sessionController.joinableGroupSnapshot(groupID: chatId) else {
            CallDLog("NewCallService cannot join group without known snapshot: \(chatId)")
            return
        }
        // The cache may predate the user leaving the group, so reconfirm the current account's group membership before joining.
        guard sessionController.isValidGroupSnapshot(snapshot) else {
            CallDLog("NewCallService ignored group join for invalid account or group: \(chatId), callID: \(snapshot.callID)")
            return
        }
        sessionController.joinGroup(snapshot)
    }

    /// Called only on app cold start or account switch, ensuring recovery completes before handling incoming calls or end business.
    func recoverActiveCalls() async {
        guard let controller = sessionController else {
            return
        }
        await controller.recoverActiveCalls()
    }

    // MARK: - Push and Chat Display

    /// Normal business Push entry; PushKit goes through receiveVoIPPush, and completion is called only after the system report completes.
    func receiveIncomingPush(dictionaryPayload: [AnyHashable: Any], completion: @escaping () -> Void) {
        handleCallPush(dictionaryPayload)
        completion()
    }

    /// Combines the group snapshot and this device's join state to produce the data needed by the chat page.
    var currentGroupCallData: GroupCallInfoData {
        sessionController?.groupCallData ?? [:]
    }

    // MARK: - Service Initialization

    /// Initialization entry after ServiceCenter finishes creating the service instance.
    func onServiceInit() {
        // ServiceCenter runs this method synchronously before returning the service instance; first restore the current logged-in account's Controller,
        // so that when PushKit cold start precedes AppRoot initialization, the CallKit Manager for the account is still available.
        configureCallService(keyPair: AccountServiceInstance()?.keyPair, deviceID: AppTool.deviceID)
    }
}
