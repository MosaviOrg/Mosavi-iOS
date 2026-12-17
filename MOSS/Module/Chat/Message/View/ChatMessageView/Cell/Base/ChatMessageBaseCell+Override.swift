//
//  ChatMessageBaseCell+Override.swift
//  MOSS
//

import MossKit

/// Provide some base function, subclass could override
extension ChatMessageBaseCell {

    @objc func cellWillDisplay(indexPath: IndexPath) {
//        let cellType = cellModel?.messageType ?? .text
//        let date = cellModel?.date ?? Date()
//        if AppTool.buildConfig == .debug {
//            ChatILog("msg \(cellType) cell will display at \(indexPath) date \(date)")
//        }
        updateBARCountdown()
    }

    @objc func cellDidEndDisplaying(indexPath: IndexPath) {}

    /// Subclass overrid this method and return could handle tap action or not
    /// Default return false
    @objc var canHandleTap: Bool {
        return false
    }

    /// Subclass overrid this method to hook handle tap action
    @objc func handleTapAction() {}

    /// Subclass overrid this method and return could add double tap gesture or not
    /// Default return false
    @objc var shouldAddDoubleTap: Bool {
        return false
    }
}
