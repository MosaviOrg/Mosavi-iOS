//
//  ChatMediaListSection.swift
//  MOSS
//

import Foundation
import MossKit

/// Time grouping rules for chat media, shared by history loading and list sections.
/// Sharing the rules keeps the Loader's query lower bound consistent with the list's group boundaries.
enum ChatMediaSectionPeriod: Equatable {
    /// This week; starts at 00:00 on Monday of this week.
    case currentWeek
    /// The part of this month earlier than this week; starts at 00:00 on the 1st of this month.
    case currentMonth
    /// Data earlier than this month, grouped by calendar month.
    case month(year: Int, month: Int)

    /// Gregorian calendar used for media grouping; the first day of the week is fixed to Monday.
    static func makeCalendar() -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale.current
        calendar.timeZone = TimeZone.current
        calendar.firstWeekday = 2
        return calendar
    }

    /// Returns the media group a date belongs to, along with the time bounds of that group for bidirectional history queries.
    static func resolve(
        for date: Date,
        relativeTo now: Date = Date(),
        calendar: Calendar = makeCalendar()
    ) -> (period: ChatMediaSectionPeriod, startDate: Date, endDate: Date) {
        let today = calendar.startOfDay(for: now)
        let weekday = calendar.component(.weekday, from: today)
        let daysFromMonday = (weekday - calendar.firstWeekday + 7) % 7
        let weekStart = calendar.date(byAdding: .day, value: -daysFromMonday, to: today) ?? today
        let monthStart = calendar.dateInterval(of: .month, for: today)?.start ?? today

        if date >= weekStart {
            return (.currentWeek, weekStart, now)
        }
        if date >= monthStart {
            return (.currentMonth, monthStart, weekStart.addingTimeInterval(-1))
        }

        let components = calendar.dateComponents([.year, .month], from: date)
        let period = ChatMediaSectionPeriod.month(
            year: components.year ?? 0,
            month: components.month ?? 0
        )
        let startDate = calendar.dateInterval(of: .month, for: date)?.start
            ?? calendar.startOfDay(for: date)
        let nextMonthStart = calendar.date(byAdding: .month, value: 1, to: startDate) ?? startDate
        return (period, startDate, nextMonthStart.addingTimeInterval(-1))
    }
}

struct ChatMediaListSection {
    private let period: ChatMediaSectionPeriod
    let title: String
    var items: [MessageModel]
}

extension ChatMediaListSection {
    static func makeSections(from models: [MessageModel], now: Date = Date()) -> [ChatMediaListSection] {
        let calendar = ChatMediaSectionPeriod.makeCalendar()
        let monthFormatter = makeMonthFormatter(calendar: calendar)

        var sections: [ChatMediaListSection] = []
        for model in models {
            let period = ChatMediaSectionPeriod.resolve(
                for: model.date,
                relativeTo: now,
                calendar: calendar
            ).period

            if sections.last?.period == period {
                sections[sections.count - 1].items.append(model)
                continue
            }

            let title: String
            switch period {
            case .currentWeek:
                title = "chat_media_gallery_section_this_week".localized
            case .currentMonth:
                title = "chat_media_gallery_section_this_month".localized
            case .month:
                title = monthFormatter.string(from: model.date)
            }
            sections.append(.init(period: period, title: title, items: [model]))
        }
        return sections
    }

    private static func makeMonthFormatter(calendar: Calendar) -> DateFormatter {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: SettingsServiceInstance.appLanguage)
        formatter.calendar = calendar
        formatter.timeZone = calendar.timeZone
        formatter.setLocalizedDateFormatFromTemplate("yMMMM")
        return formatter
    }
}
