//
//  ChatHistoryMessageLoadView+Action.swift
//  MOSS
//

import MossClientUI

extension ChatHistoryMessageLoadView {
    func retryAction() {
        delegate?.didRetry()
    }

    func closeAction() {
        // Dismiss the history message loading view
        closeConfirm()
    }

    func closeConfirm() {
        MSAlert.showAlert(
            title: "chats_syncing_history_close_retry_popup_content".localized,
            rightHandler: { [weak self] in
                // self?.closeFailedView()
                self?.delegate?.didCloseFailedView()
            }
        )
    }
}
