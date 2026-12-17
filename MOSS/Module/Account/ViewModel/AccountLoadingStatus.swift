//
//  AccountLoadingStatus.swift
//  MOSS
//

import Foundation

/// Account login has three steps; each step runs only if the previous one succeeded
/// 1. Load user data and Relay info
/// 2. Load contact info
/// 3. Load chat info
enum AccountLoginLoadingStatus {
    case initialize
    case userDataFinish
    case contactFinish
    case chatFinish
    case failed

    var loadingText: String {
        var text = ""
        switch self {
        case .initialize:
            text += "sign_in_loading_profile_ing".localized
        case .userDataFinish:
            text += ("sign_in_loading_profile_success".localized + "\n")
            text += "sign_in_loading_contact_list_ing".localized
        case .contactFinish:
            text += ("sign_in_loading_profile_success".localized + "\n")
            text += ("sign_in_loading_contact_list_success".localized + "\n")
            text += ("sign_in_loading_chat_list_ing".localized)
        case .chatFinish:
            text += ("sign_in_loading_profile_success".localized + "\n")
            text += ("sign_in_loading_contact_list_success".localized + "\n")
            text += ("sign_in_loading_chat_list_success".localized)
        case .failed:
            break
        }
        return text
    }
}

enum AccountSignupLoadingStatus {
    case loading
    case succeed
    case failed

    var loadingText: String {
        switch self {
        case .loading:
            return "universal_loading".localized
        case .succeed:
            return "universal_loading".localized
        case .failed:
            return ""
        }
    }
}

extension HistoryEventTaskType {
    var loadingStatus: AccountLoginLoadingStatus {
        switch self {
        case .groupUpgrade, .bot:
            return .userDataFinish
        case .userMetadata:
            return .userDataFinish
        case .contactRelationship, .chatExtAttrSent, .repairDMChat, .addChatOfMe, .group, .channel, .burnAfterReadTTL:
            return .contactFinish
        case .initializeSince:
            return .chatFinish
        }
    }
}
