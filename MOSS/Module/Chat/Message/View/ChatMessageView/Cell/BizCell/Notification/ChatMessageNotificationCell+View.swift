//
//  ChatMessageNotificationCell+View.swift
//  MOSS
//

import SnapKit

extension ChatMessageNotificationCell {

    func setupNotificationView() {
        // The notification view has only one style; it is created on first display and reused afterwards.
        guard let model = notificationModel,
              notificationView == nil else {
            return
        }
        setupNormalUI(model: model)
        // Reset constraints first as if the BAR is not shown.
        hideBARCountdown(isHidden: false)
    }

    func setupNormalUI(model: MessageNotificationModel) {
        if let view = normalView {
            notificationView = view
            notificationView?.isHidden = false
            // The text length may change, so update the text size.
            notificationView?.updateTextSize(model.textSize)
        } else {
            let view = ChatMsgNotificationView(textSize: model.textSize)
            notificationView = view
            wrapperView.addSubview(view)
        }
    }

    func setupConstraintsWithoutBARCountdown(view: ChatMsgNotificationView) {
        view.snp.remakeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    func setupConstraintsWithBARCountdown(view: ChatMsgNotificationView) {
        view.snp.remakeConstraints { make in
            make.top.bottom.equalToSuperview()
            make.left.equalTo(countDownView.snp.right).offset(MessageCellBaseUI.Notification.labelCountdownSpacing)
            make.right.equalToSuperview()
        }
    }
}
