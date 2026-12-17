//
//  MessageNotificationModel+Type.swift
//  MOSS
//

import MossClientDB

extension MessageNotificationModel {
    enum ModelType: Equatable {
        case deletedHint
        case startChatHint
        case disappearing
        case notification(notificationMessage: NotificationMessage?)

        /// Custom equality that ignores associated values
        static func == (lhs: ModelType, rhs: ModelType) -> Bool {
            switch (lhs, rhs) {
            case (.deletedHint, .deletedHint),
                 (.startChatHint, .startChatHint),
                 (.disappearing, .disappearing),
                 (.notification, .notification):
                return true
            default:
                return false
            }
        }
    }
}
