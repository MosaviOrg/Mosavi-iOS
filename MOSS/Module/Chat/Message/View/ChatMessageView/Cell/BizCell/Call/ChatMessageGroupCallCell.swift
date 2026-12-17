//
//  ChatMessageGroupCallCell.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit
import YYText

class ChatMessageGroupCallCell: ChatMessageBaseCell {
    var groupCallModel: MessageGroupCallModel? {
        return cellModel as? MessageGroupCallModel
    }

    override func updateUI() {
        super.updateUI()
        guard let groupCallModel,
              let callText = groupCallModel.groupCallText else {
            callTextLabel.text = nil
            return
        }
        callTextLabel.text = callText
    }

    override func hideBARCountdown(isHidden: Bool) {
        super.hideBARCountdown(isHidden: isHidden)
        if isHidden {
            callTextLabel.snp.remakeConstraints { make in
                make.edges.equalToSuperview()
            }
        } else {
            callTextLabel.snp.remakeConstraints { make in
                make.left.equalTo(countDownView.snp.right).offset(4)
                make.top.bottom.right.equalToSuperview()
            }
        }
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        updateUI()
    }

    // MARK: - UI

    override func setupSubviews() {
        super.setupSubviews()
        countDownView.removeFromSuperview()
        containerView.addSubview(wrapperView)
        wrapperView.addSubview(countDownView)
        wrapperView.addSubview(callTextLabel)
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
            make.centerY.equalTo(callTextLabel)
        }
        callTextLabel.snp.makeConstraints { make in
            make.left.equalTo(countDownView.snp.right).offset(4)
            make.top.bottom.right.equalToSuperview()
        }
    }

    lazy var wrapperView: UIView = {
        let view = UIView()
        return view
    }()

    lazy var callTextLabel: UILabel = {
        let label = UILabel()
        label.font = CHAT_NOTIFICATION_TEXT_FONT
        label.textColor = .textColorPlaceholder
        label.numberOfLines = 0
        label.textAlignment = .center
        return label
    }()
}
