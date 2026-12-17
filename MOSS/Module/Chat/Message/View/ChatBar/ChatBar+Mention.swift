//
//  ChatBar+Mention.swift
//  MOSS
//

extension ChatBar {

    func addMentionMark() {
        textView.becomeFirstResponder()
    }

    func addMentionAll() {
        let mutableAttributedString = NSMutableAttributedString(attributedString: currentAttributedText)
        let replacementRange = mentionReplacementRange()

        let mentionAttributedString = NSAttributedString.mentionAttributedString(
            mentionName: NSAttributedString.MentionAllName,
            pubkey: NSAttributedString.MentionAllPubkey
        )
        mutableAttributedString.replaceCharacters(in: replacementRange, with: mentionAttributedString)

        setTextViewAttributedText(
            mutableAttributedString,
            selectedRange: NSRange(location: replacementRange.location + mentionAttributedString.length, length: 0)
        )
        textView.becomeFirstResponder()
    }

    func addMentionMembers(pubkeyList: [String], nameList: [String]) {
        let mutableAttributedString = NSMutableAttributedString(attributedString: currentAttributedText)
        let replacementRange = mentionReplacementRange()
        let mentionText = NSMutableAttributedString()

        for i in 0..<pubkeyList.count {
            let pubkey = pubkeyList[i]
            let name = nameList[i]
            let mentionAttributedString = NSAttributedString.mentionAttributedString(
                mentionName: "@\(name) ",
                pubkey: pubkey
            )
            mentionText.append(mentionAttributedString)
        }
        mutableAttributedString.replaceCharacters(in: replacementRange, with: mentionText)

        setTextViewAttributedText(
            mutableAttributedString,
            selectedRange: NSRange(location: replacementRange.location + mentionText.length, length: 0)
        )
        textView.becomeFirstResponder()
    }

    private func mentionReplacementRange() -> NSRange {
        let selectedLocation = textView.selectedRange.location
        guard selectedLocation > 0 else {
            return NSRange(location: 0, length: 0)
        }

        let previousRange = NSRange(location: selectedLocation - 1, length: 1)
        let previousText = (currentAttributedText.string as NSString).substring(with: previousRange)
        return previousText == "@" ? previousRange : NSRange(location: selectedLocation, length: 0)
    }
}
