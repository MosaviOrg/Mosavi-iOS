//
//  MomentsPostModel+Info.swift
//  MOSS
//

import MossClientUI
import MossKit

extension MomentsPostModel {
    static var relativeTimeFormatter = RelativeTimeFormatter()

    private var relativeTimeFormatter: RelativeTimeFormatter {
        let lang = SettingsServiceInstance.appLanguage
        Self.relativeTimeFormatter.locale = Locale(identifier: lang)
        return Self.relativeTimeFormatter
    }

    var relativeTimeString: String {
        return relativeTimeFormatter.string(from: publishedAt)
    }

    var normalTimeString: String {
        return TimeTextFormatter.normalTimeText(time: publishedAt)
    }
}
