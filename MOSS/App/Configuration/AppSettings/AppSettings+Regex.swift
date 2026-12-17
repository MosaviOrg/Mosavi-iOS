//
//  AppSettings+Regex.swift
//  MOSS
//

extension AppSettings {
    struct Regex {
        /// Brand names (and similar spellings) disallowed by default.
        private static let mosaviForbiddenNamePatterns = ["[mMмМμµ][ ._-]*[oO0оОοΟø][ ._-]*[sS5$ѕЅ§][ ._-]*[aA4@аАαΑ][ ._-]*[vVνυ][ ._-]*[iI1lLіІιΙ|!]"]

        /// Default rule used when there is no remote config.
        static var defaultForbiddenNamePatterns: [String] {
            return mosaviForbiddenNamePatterns
        }

        /// Regular expressions for disallowed names; can be overridden via remote config.
        /// By default covers the app brand and its case, Leet and Unicode homoglyph variants, allowing [ ._-] separators between letters.
        /// Use together with the IGNORE_CASE flag.
        /// An empty array disables remote-configured sensitive word filtering
        static var forbiddenNamePatterns: [String] {
            return remoteConfig(.regex).value("forbidden_name_patterns") ?? defaultForbiddenNamePatterns
        }
    }
}
