//
//  ChatMessageRecallCell.swift
//  MOSS
//

import MossClientUI
import SnapKit
import UIKit
import YYText

class ChatMessageRecallCell: ChatMessageBaseCell {

    var recallModel: MessageRecallModel? {
        return cellModel as? MessageRecallModel
    }

    override func updateUI() {
        super.updateUI()
        if let recallModel {
            recallLabel.attributedText = recallModel.recallText
        } else {
            recallLabel.attributedText = nil
        }
    }

    override func hideBARCountdown(isHidden: Bool) {
        super.hideBARCountdown(isHidden: isHidden)
        if isHidden {
            recallLabel.snp.remakeConstraints { make in
                make.edges.equalToSuperview()
            }
        } else {
            recallLabel.snp.remakeConstraints { make in
                make.left.equalTo(countDownView.snp.right).offset(MessageCellBaseUI.Notification.labelCountdownSpacing)
                make.top.bottom.right.equalToSuperview()
                make.width.equalTo(recallModel?.textWidth ?? 0)
            }
        }
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        recallModel?.buildAttributedText()
        recallLabel.attributedText = recallModel?.recallText
    }

    // MARK: UI
    override func setupSubviews() {
        super.setupSubviews()
        countDownView.removeFromSuperview()
        containerView.addSubview(wrapperView)
        wrapperView.addSubview(recallLabel)
        wrapperView.addSubview(countDownView)
    }

    override func buildConstraints() {
        super.buildConstraints()
        wrapperView.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview()
            make.centerX.equalToSuperview()
            make.left.greaterThanOrEqualToSuperview()
            make.right.lessThanOrEqualToSuperview()
        }
        countDownView.snp.remakeConstraints { make in
            make.width.height.equalTo(MessageCellBaseUI.Notification.countDownWH)
            make.left.equalToSuperview()
            make.centerY.equalTo(recallLabel)
        }
        recallLabel.snp.makeConstraints { make in
            make.left.equalTo(countDownView.snp.right).offset(MessageCellBaseUI.Notification.labelCountdownSpacing)
            make.top.bottom.right.equalToSuperview()
        }
    }

    lazy var wrapperView: UIView = {
        let view = UIView()
        return view
    }()

    lazy var recallLabel: YYLabel = {
        let label = YYLabel()
        label.font = CHAT_NOTIFICATION_TEXT_FONT
        label.textColor = .textColorPlaceholder
        label.numberOfLines = 0
        label.textAlignment = .center
        label.isUserInteractionEnabled = true
        let tapGesture = UITapGestureRecognizer()
        tapGesture.cancelsTouchesInView = false
        label.addGestureRecognizer(tapGesture)

        return label
    }()
}
