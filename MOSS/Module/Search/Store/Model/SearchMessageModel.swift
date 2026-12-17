//
//  SearchMessageModel.swift
//  MOSS
//

import MossClientDB
import Foundation
import MossKit
import MossClientUI

class SearchMessageModel: SearchBaseModel {

    // MARK: - Public

    var messageID: String = ""
    var messagePlainText: String = ""
    var createdAt: Int64 = 0

    var descText: String {
        return messagePlainText.trimmed
    }

    var timeText: String? {
        let maxTime = createdAt
        if maxTime == 0 {
            return nil
        }
        let time = Date(timeIntervalSince1970: TimeInterval(maxTime))
        return TimeTextFormatter.messageTimeText(time: time)
    }

    var descAttributeText: NSAttributedString?

    func updateMessage(messageEntity: MessageEntity) {
        self.messageID = messageEntity.id
        let plaintext = messageEntity.plaintext.trimmed
        self.messagePlainText = plaintext.replacingNewlinesWithSpaces()
        self.createdAt = messageEntity.createdAt
        calculateSearchTextRange()
        descAttributeText = buildDescAttributeText()
    }

    // MARK: - Override

    private var textSearchRanges: [NSRange] = []
    override func calculateSearchTextRange() {
        // Get all substring range
        var ranges: [NSRange] = []
        var start = messagePlainText.startIndex
        let end = messagePlainText.endIndex

        while let range = messagePlainText.range(of: searchText, range: start..<end) {
            let nsRange = NSRange(range, in: messagePlainText)
            ranges.append(nsRange)
            start = range.upperBound
        }
        textSearchRanges = ranges
    }

    override func isEqualTo(model: SearchBaseModel) -> Bool {
        if let msgModel = model as? SearchMessageModel {
            return messageID == msgModel.messageID
        } else {
            return super.isEqualTo(model: model)
        }
    }

    // MARK: - Private

    private func buildDescAttributeText() -> NSAttributedString {
        let descLeftPadding = SearchBaseUI.Cell.avatarWH + SearchBaseUI.Cell.lrPadding * 2.0
        let descRightPadding = SearchBaseUI.Cell.lrPadding
        let labelWidth = SCREEN_WIDTH - descLeftPadding - descRightPadding

        let fullString = messagePlainText
        var substring = searchText

        let font = SEARCH_DESC_FONT
        let color = UIColor.textColorPlaceholder
        let tokenColor = UIColor.error6

        // 0. Convert full and sub to lowercase
        let lowFullString = fullString.lowercased()
        let lowSubString = substring.lowercased()

        // 1. Locate the substring in the long string using the lowercase versions
        guard let range = lowFullString.range(of: lowSubString) else {
            return NSAttributedString(string: fullString)
        }

        // 1.5 Because of case differences, re-extract the substring from fullString using the range
        substring = String(fullString[range])

        // 2. Calculate the sizes of the substring and the other text
        let nsRange = NSRange(range, in: fullString)
        let attributedString = NSMutableAttributedString(string: fullString)
        attributedString.addAttribute(.foregroundColor, value: color, range: NSRange(location: 0, length: fullString.utf16.count))
        attributedString.addAttribute(.foregroundColor, value: tokenColor, range: nsRange)

        // Calculate the width of the substring
        let substringWidth = (substring as NSString).size(withAttributes: [.font: font]).width

        // If the substring width is already greater than the label width, return the truncated substring directly
        if substringWidth > labelWidth {
            return NSAttributedString(string: substring, attributes: [.foregroundColor: tokenColor, .font: font])
        }

        // 3. Truncate the string
        let ellipsis = "..."
        let ellipsisWidth = (ellipsis as NSString).size(withAttributes: [.font: font]).width

        var leftSubstring = ""
        var rightSubstring = ""

        let fullNSString = fullString as NSString
        // Extract the left substring with NSString + NSRange to avoid index out-of-bounds (positions may differ after lowercased)
        if nsRange.location > 0 {
            let leftNSRange = NSRange(location: 0, length: nsRange.location)
            if NSMaxRange(leftNSRange) <= fullNSString.length {
                leftSubstring = fullNSString.substring(with: leftNSRange)
            }
        }

        // Extract the right substring with NSString + NSRange, likewise avoiding range errors
        let endLocation = nsRange.location + nsRange.length
        if endLocation < fullNSString.length {
            let rightNSRange = NSRange(location: endLocation, length: fullNSString.length - endLocation)
            if NSMaxRange(rightNSRange) <= fullNSString.length {
                rightSubstring = fullNSString.substring(with: rightNSRange)
            }
        }

        // Calculate the width of the right substring
        let rightSubstringWidth = (rightSubstring as NSString).size(withAttributes: [.font: font]).width

        // Width reserved on the right of the substring, at most 120.0
        let rightReservedWidth = min(rightSubstringWidth, 120.0)

        // Trim the left text so the substring can be displayed on screen
        var leftSubstringWidth = (leftSubstring as NSString).size(withAttributes: [.font: font]).width
        var leftSubstringTrimmed = false
        while ellipsisWidth + leftSubstringWidth + substringWidth > (labelWidth - rightReservedWidth) && !leftSubstring.isEmpty {
            leftSubstring.removeFirst()
            leftSubstringWidth = (leftSubstring as NSString).size(withAttributes: [.font: font]).width
            leftSubstringTrimmed = true
        }

        // Build the final string
        let finalString: String
        if leftSubstringTrimmed {
            finalString = ellipsis + leftSubstring + substring + rightSubstring
        } else {
            finalString = leftSubstring + substring + rightSubstring
        }

        let finalAttributedString = NSMutableAttributedString(string: finalString)
        finalAttributedString.addAttribute(.foregroundColor, value: color, range: NSRange(location: 0, length: finalString.utf16.count))

        if let substringRange = finalString.range(of: substring) {
            finalAttributedString.addAttribute(.foregroundColor, value: tokenColor, range: NSRange(substringRange, in: finalString))
        }

        return finalAttributedString
    }
}
