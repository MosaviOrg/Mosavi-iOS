//
//  MessageDateModel.swift
//  MOSS
//

import MossClientDB
import UIKit
import MossKit

class MessageDateModel: MessageModel {

    static func buildDateModel(date: Date, chatType: ChatType, chatID: String) -> MessageDateModel {
        let messageID = "message_id_\(date.timeIntervalSince1970)"

        let model = MessageDateModel(messageID: messageID,
                                     userID: "date",
                                     chatType: chatType,
                                     chatID: chatID,
                                     date: date,
                                     messageType: .date,
                                     sendStatus: .success)
        model.calculateLayout()
        return model
    }

    static func buildDateModel(createdAt: Int64, chatType: ChatType, chatID: String) -> MessageDateModel {
        let date = Date(timeIntervalSince1970: TimeInterval(createdAt))
        return buildDateModel(date: date, chatType: chatType, chatID: chatID)
    }

    override var ownerType: MessageOwnerType {
        return .system
    }

    /// No need update user
    override func updateUserModel() {}

    let DATE_TEXT_HEIGHT = 16.0
    override func calculateLayout() {
        layoutModel.containerTBPadding = MessageCellBaseUI.systemCellTBInset
        let width = SCREEN_WIDTH - MessageCellBaseUI.cellLRInset * 2.0
        layoutModel.containerSize = .init(width: width, height: DATE_TEXT_HEIGHT)
    }

    var dateMonthDayText: String {
        let now = Date.now
        let locale = Locale(identifier: SettingsServiceInstance.appLanguage)
        formatter.locale = locale
        // Check if the date is within this year
        if calendar.isDate(date, equalTo: now, toGranularity: .year) {
            formatter.dateFormat = DateFormatter.dateFormat(fromTemplate: "MMMd", options: 0, locale: locale)
            return formatter.string(from: date)
        }
        // For dates before this year
        formatter.dateFormat = DateFormatter.dateFormat(fromTemplate: "yyyyMMMd", options: 0, locale: locale)
        return formatter.string(from: date)
    }
}

extension MessageDateModel {
    static var dateFormatter = DateFormatter()
    var formatter: DateFormatter {
        return Self.dateFormatter
    }
    static var calendar = Calendar.current
    var calendar: Calendar {
        return Self.calendar
    }
}
