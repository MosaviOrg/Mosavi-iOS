//
//  Misc.swift
//  MOSS
//

import Foundation
import MossClientCore

/// Set of zero-width/invisible characters, used for preprocessing in sensitive content detection
private let invisibleScalars: Set<UnicodeScalar> = [
    "\u{200B}",  // Zero Width Space
    "\u{200C}",  // Zero Width Non-Joiner
    "\u{200D}",  // Zero Width Joiner
    "\u{2060}",  // Word Joiner
    "\u{FEFF}",  // Byte Order Mark / Zero Width No-Break Space
    "\u{00AD}"  // Soft Hyphen
]

/// Checks whether a string contains the app brand or its variants; the default regex supports case, Leet and Unicode homoglyph variants, and allows [ ._-] separators between letters.
/// - Parameter str: The string to check
/// - Returns: true if no sensitive content is found, false if it contains sensitive content
func verifySensitiveContent(_ str: String?) -> Bool {
    guard let str, !str.isEmpty else {
        return true
    }
    // An empty array disables remote-configured sensitive word filtering; return true directly
    let patterns = AppSettings.Regex.forbiddenNamePatterns
    if patterns.isEmpty {
        return true
    }

    // Preprocessing: fullwidth ASCII (U+FF01–U+FF5E) → halfwidth,
    // then strip zero-width/invisible characters (hard to express in config regexes)
    let processedScalars = str.unicodeScalars.compactMap { scalar -> UnicodeScalar? in
        // Filter zero-width/invisible characters
        if invisibleScalars.contains(scalar) {
            return nil
        }
        // Map fullwidth ASCII to the corresponding halfwidth ASCII
        if scalar.value >= 0xFF01 && scalar.value <= 0xFF5E {
            return UnicodeScalar(scalar.value - 0xFEE0)!
        }
        return scalar
    }
    let cleaned = String(String.UnicodeScalarView(processedScalars))
    let range = NSRange(cleaned.startIndex..., in: cleaned)
    // Try the remote-configured regex array; return false if any of them matches
    for pattern in patterns {
        do {
            let regex = try NSRegularExpression(pattern: pattern, options: [.caseInsensitive])
            if regex.firstMatch(in: cleaned, options: [], range: range) != nil {
                return false
            }
        } catch {
            MSLogger.error("verifySensitiveContent regex error for pattern: \(pattern), error: \(error)")
        }
    }
    // If all remote-configured regexes fail (cannot be parsed), fall back to the default regex
    if patterns.isEmpty || patterns.allSatisfy({ (try? NSRegularExpression(pattern: $0, options: [])) == nil }) {
        for defaultPattern in AppSettings.Regex.defaultForbiddenNamePatterns {
            if let defaultRegex = try? NSRegularExpression(pattern: defaultPattern, options: [.caseInsensitive]), defaultRegex.firstMatch(in: cleaned, options: [], range: range) != nil {
                return false
            }
        }
    }
    return true
}
