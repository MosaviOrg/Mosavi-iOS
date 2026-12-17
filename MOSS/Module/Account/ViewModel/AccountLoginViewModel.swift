//
//  AccountLoginViewModel.swift
//  MOSS
//

import Foundation
import MossClientRelay
import MossNostrKit

public enum LoginError: Error {
    case invalidKey
    case getMetadata
    case userDeleted
    case appNotActive

    var alertDescription: String {
        switch self {
        case .invalidKey:
            return "sign_in_invalid_key_value".localized
        case .getMetadata:
            return "sign_in_loading_profile_fail".localized
        case .userDeleted:
            return "sign_in_invalid_account_delete".localized
        case .appNotActive:
            return "app is not active."
        }
    }
}

class AccountLoginViewModel {

    public var loadingStatusChangedBlock: ((AccountLoginLoadingStatus) -> Void)?

    /// Login user key pair; assigned when Next is tapped
    public var inputText: String?

    private var keyPair: KeyPair?

    private var historyEventTaskManager: HistoryEventTaskManager?

    /// User taps Next to finish login
    /// Build key pair --> fetch account info --> generate UserAccount
    public func finishLogin() async throws -> UserAccount {
        do {
            try setKeyPair()
            guard let keyPair else {
                throw LoginError.invalidKey
            }
            loadingStatusChangedBlock?(.initialize)

            historyEventTaskManager = try HistoryEventTaskManager(keyPair: keyPair, from: .login)
            historyEventTaskManager?.delegate = self

            let tasksResult = try await historyEventTaskManager?.startTasks()

            // Build UserAccount
            let userAccount: UserAccount
            let userMetadataTaskResult = tasksResult?[.userMetadata]
            if case .fetchSucceed(let data) = userMetadataTaskResult, let metadata = data as? UserMetadata {
                userAccount = UserAccount(keyPair: keyPair, metadata: metadata)
            } else {
                throw LoginError.getMetadata
            }

            historyEventTaskManager = nil
            return userAccount
        } catch {
            historyEventTaskManager = nil
            throw error
        }
    }

    public var inputKeyPair: KeyPair? {
        guard let inputText else {
            return nil
        }
        if inputText.isValidPrivateHex {
            return KeyPair(privateKeyHex: inputText)
        } else if inputText.isValidNsec {
            return KeyPair(nsec: inputText)
        }
        return nil
    }

    public func setKeyPair() throws {
        if let inputKeyPair {
            keyPair = inputKeyPair
        } else {
            throw LoginError.invalidKey
        }
    }
}

extension AccountLoginViewModel: HistoryEventTaskManagerDelegate {
    func taskDidFinish(type: HistoryEventTaskType, result: HistoryEventTaskResult) throws {
        switch type {
        case .userMetadata:
            switch result {
            case .fetchFailed(let error):
                // error is EventsFetcherError
                throw error
            case .fetchSucceed(let data):
                if let userMetadata = data as? UserMetadata, userMetadata.deleted == true {
                    throw LoginError.userDeleted
                }
                loadingStatusChangedBlock?(.userDataFinish)
            }

        case .group:
            switch result {
            case .fetchFailed(let error):
                throw error
            case .fetchSucceed:
                loadingStatusChangedBlock?(.contactFinish)
            }

        case .initializeSince:
            // always succeed
            loadingStatusChangedBlock?(.chatFinish)

        default:
            switch result {
            case .fetchFailed(let error):
                throw error
            case .fetchSucceed:
                break
            }
        }
    }
}

extension AccountLoginViewModel: CustomStringConvertible {
    var description: String {
        return "inputText: \(String(describing: inputText?.maskString()))"
    }
}
