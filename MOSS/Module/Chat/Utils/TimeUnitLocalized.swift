//
//  TimeUnitLocalized.swift
//  MOSS
//

/// Localized time units
enum TimeUnitLocalized: String, CaseIterable {
    case week = "chat_disappear_msg_time_unit_week_generic"
    case day = "chat_disappear_msg_time_unit_day_generic"
    case hour = "chat_disappear_msg_time_unit_hour_generic"
    case minute = "chat_disappear_msg_time_unit_minute_generic"
    case second = "chat_disappear_msg_time_unit_second_generic"

    var localized: String {
        return self.rawValue.localized
    }

    var inSeconds: Int {
        switch self {
        case .week:
            return 60 * 60 * 24 * 7
        case .day:
            return 60 * 60 * 24
        case .hour:
            return 60 * 60
        case .minute:
            return 60
        case .second:
            return 1
        }
    }

    func joinedValueAndUnit(_ value: String) -> String {
        return "\(value)\(self.localized)"
    }

    /// Converts seconds to a localized time string
    /// 3600 seconds -> "1 hour"
    static func localizedDurationString(_ second: Int, precision: Int = 2) -> String {
        let (value, unit) = convertToTimeUnit(second, precision: precision)
        return unit.joinedValueAndUnit("\(value)")
    }

    static func convertToTimeUnit(_ second: Int, precision: Int = 2) -> (value: Decimal, unit: TimeUnitLocalized) {
        for unit in TimeUnitLocalized.allCases {
            let result = unit.inTimeUnit(second, precision: precision)
            if result >= 1 {
                return (result, unit)
            }
        }
        // If no suitable unit is found, default to seconds
        return (Decimal(second), .second)
    }

    func inTimeUnit(_ second: Int, precision: Int = 2) -> Decimal {
        let value = Decimal(second) / Decimal(self.inSeconds)

        var roundedValue = Decimal()
        var valueCopy = value
        // .down rounds down
        // .up rounds up
        NSDecimalRound(&roundedValue, &valueCopy, precision, .down)
        return roundedValue
    }
}
