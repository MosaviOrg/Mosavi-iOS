//
//  ChatBar+Voice.swift
//  MOSS
//

import Foundation

extension ChatBar {
    static let MAX_RECORD_TIME: TimeInterval = 60.0

    public func resetTalkButton() {
        talkButton.reset()
    }

    internal func setupTalkButton() {
        talkButton.touchBegin = { [weak self] in
            self?.delegate?.startRecording()
        }
        talkButton.touchMove = { [weak self] cancel in
            self?.delegate?.willCancelRecording(cancel: cancel)
        }
        talkButton.touchCancel = { [weak self] in
            self?.delegate?.didCancelRecording()
        }
        talkButton.touchEnd = { [weak self] in
            self?.delegate?.finishedRecording()
        }
    }
}
