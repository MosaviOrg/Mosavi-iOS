//
//  ChatBurnAfterReadSettingsCellType.swift
//  MOSS
//

import MossClientUI
import MossClientDB

enum ChatBurnAfterReadSettingsCellType: CaseIterable {
    case fourWeeks
    case oneWeek
    case oneDay
    case eightHours
    case oneHour
    case fiveMinutes

    case customTime

    var cellHeight: CGFloat {
        return ChatBurnAfterReadSettingsCellType.height
    }

    var title: String {
        switch self {
        case .fourWeeks:
            return TimeUnitLocalized.week.joinedValueAndUnit("4")
        case .oneWeek:
            return TimeUnitLocalized.week.joinedValueAndUnit("1")
        case .oneDay:
            return TimeUnitLocalized.day.joinedValueAndUnit("1")
        case .eightHours:
            return TimeUnitLocalized.hour.joinedValueAndUnit("8")
        case .oneHour:
            return TimeUnitLocalized.hour.joinedValueAndUnit("1")
        case .fiveMinutes:
            return TimeUnitLocalized.minute.joinedValueAndUnit("5")
        case .customTime:
            return "chat_disappear_msg_custom_time_picker_title".localized
        }
    }

    var cellClass: BaseTableViewCell.Type {
        switch self {
        case .fourWeeks, .oneWeek, .oneDay, .eightHours, .oneHour, .fiveMinutes:
            return ChatBurnAfterReadSettingsPresetCell.self
        case .customTime:
            return ChatBurnAfterReadSettingsCustomCell.self
        }
    }

    var cellIdentifier: String {
        return cellClass.cellIdentifier
    }

    var durationInSeconds: Int {
        switch self {
        case .fourWeeks:
            return 60 * 60 * 24 * 28  // 4 weeks
        case .oneWeek:
            return 60 * 60 * 24 * 7  // 1 week
        case .oneDay:
            return 60 * 60 * 24  // 1 day
        case .eightHours:
            return 60 * 60 * 8  // 8 hours
        case .oneHour:
            return 60 * 60  // 1 hour
        case .fiveMinutes:
            return 60 * 5  // 5 minutes
        case .customTime:
            return -1  // Custom time, no predefined value
        }
    }

    init?(_ ttlContent: BurnAfterReadTTLContent?) {
        guard let content = ttlContent else {
            return nil
        }
        switch content.type {
        case .custom:
            self = .customTime
        case .preset:
            let matched = ChatBurnAfterReadSettingsCellType.allCases.first { $0.durationInSeconds == content.ttl }
            self = matched ?? .customTime  // Default to custom if no match found
        }
    }
}

extension ChatBurnAfterReadSettingsCellType {
    static var height: CGFloat {
        return 54
    }
}
