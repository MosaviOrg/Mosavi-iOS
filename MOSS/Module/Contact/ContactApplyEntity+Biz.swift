//
//  ContactApplyEntity+Biz.swift
//  MOSS
//

import MossClientDB
import Foundation

extension ContactApplyEntity {
    func displayReplyText(userEntity: UserMetadataEntity? = nil) -> String {
        var text = ""
        if direction == .fromMe {
            text += "chat_single_content_me".localized
        } else if let name = userEntity?.aliasUserName {
            text += name
        }
        text += "universal_label_separator".localized
        if let reply = self.text {
            text += reply
        } else {
            text += "chat_single_content_default_greetings".localized
        }
        return text
    }
}

extension ContactApplyEntity {
    
    /// Apply expire time is three days
    var ApplyExpiredTimeInterval: TimeInterval {
        return (3 * 24 * 60 * 60)
    }

    /// Return true if state == .apply.
    /// And apply time older than `ApplyExpiredTimeInterval`
    var applyExpired: Bool {
        guard state == .apply else {
            return false
        }
        return createdExpired
    }

    /// Return createdAt time older than `ApplyExpiredTimeInterval`
    var createdExpired: Bool {
        let currentTime = Date().currentTimestamp
        let expiredTime = currentTime - Int(ApplyExpiredTimeInterval)
        if createdAt < expiredTime {
            return true
        }
        return false
    }

    var stateDisplayText: String {
        if applyExpired {
            return "friend_request_status_expired".localized
        }
        if direction == .fromMe {
            if state == .apply {
                return "friend_request_status_waiting".localized
            } else if state == .added {
                return "friend_request_status_added".localized
            }
        } else if direction == .fromOther {
            if state == .apply {
                return "friend_request_status_view".localized
            } else if state == .added {
                return "friend_request_status_added".localized
            }
        }
        return ""
    }

    var stateDisplayColor: UIColor {
        if direction == .fromOther && state == .apply {
            return .brand7
        }
        return .textColorPlaceholder
    }
}
