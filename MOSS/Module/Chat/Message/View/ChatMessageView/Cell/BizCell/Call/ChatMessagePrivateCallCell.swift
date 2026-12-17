//
//  ChatMessagePrivateCallCell.swift
//  MOSS
//

import MossClientUI
import Foundation
import SnapKit

class ChatMessagePrivateCallCell: ChatMessageBaseCell {

    var callModel: MessagePrivateCallModel? {
        return cellModel as? MessagePrivateCallModel
    }

    // MARK: - UI

    override func updateUI() {
        super.updateUI()
        let selfIsCaller = callModel?.selfIsCaller == true
        let isVideo = callModel?.isVideo == true
        angleView.image = selfIsCaller ? .messageAngleSelf : .messageAngleOther
        backView.backgroundColor = selfIsCaller ? .brand7 : .bgColorContainer
        if selfIsCaller {
            iconView.image = isVideo ? .callVideoSelfCell24 : .callVoiceSelfCell24
        } else {
            iconView.image = isVideo ? .callVideoCell24 : .callVoiceCell24
        }
        callLabel.textColor = selfIsCaller ? .black90 : .textColorPrimary
        callLabel.text = callModel?.callText
        rebuildConstraints()
    }

    private func rebuildConstraints() {
        let selfIsCaller = callModel?.selfIsCaller == true
        backView.snp.remakeConstraints { make in
            make.top.bottom.equalToSuperview()
            if selfIsCaller {
                make.left.equalToSuperview()
                make.right.equalToSuperview().inset(angleWidth)
            } else {
                make.right.equalToSuperview()
                make.left.equalToSuperview().offset(angleWidth)
            }
        }
        angleView.snp.remakeConstraints { make in
            make.centerY.equalTo(avatarView)
            make.width.equalTo(angleWidth)
            if selfIsCaller {
                make.left.equalTo(backView.snp.right)
            } else {
                make.right.equalTo(backView.snp.left)
            }
        }
        iconView.snp.remakeConstraints { make in
            make.width.height.equalTo(MessageCellBaseUI.Call.iconWH)
            make.centerY.equalToSuperview()
            if selfIsCaller {
                make.right.equalToSuperview().inset(lrOffset)
            } else {
                make.left.equalToSuperview().offset(lrOffset)
            }
        }
        callLabel.snp.remakeConstraints { make in
            make.centerY.equalToSuperview()
            if selfIsCaller {
                make.left.equalToSuperview().offset(lrOffset)
                make.right.equalTo(iconView.snp.left)
            } else {
                make.left.equalTo(iconView.snp.right)
                make.right.equalToSuperview().inset(lrOffset)
            }
        }
    }

    // MARK: - Subview

    let lrOffset = MessageCellBaseUI.Call.lrOffset
    let angleWidth = MessageCellBaseUI.Text.angleWidth
    override func setupSubviews() {
        super.setupSubviews()
        containerView.addSubview(backView)
        containerView.addSubview(angleView)
        backView.addSubview(iconView)
        backView.addSubview(callLabel)
    }

    override func buildConstraints() {
        super.buildConstraints()
        backView.snp.makeConstraints { make in
            make.left.top.bottom.equalToSuperview()
            make.right.equalToSuperview().inset(angleWidth)
        }
        angleView.snp.makeConstraints { make in
            make.centerY.equalTo(avatarView)
            make.width.equalTo(angleWidth)
            make.left.equalTo(backView.snp.right)
        }
        iconView.snp.makeConstraints { make in
            make.width.height.equalTo(MessageCellBaseUI.Call.iconWH)
            make.right.equalToSuperview().inset(lrOffset)
            make.centerY.equalToSuperview()
        }
        callLabel.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(lrOffset)
            make.right.equalTo(iconView.snp.left)
            make.centerY.equalToSuperview()
        }
    }

    lazy var backView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 4.0
        return view
    }()

    lazy var angleView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .center
        return imageView
    }()

    lazy var iconView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .center
        return imageView
    }()

    lazy var callLabel: UILabel = {
        let label = UILabel()
        label.font = CHAT_TEXT_FONT
        label.textColor = .textColorPrimary
        label.numberOfLines = 0
        return label
    }()
}
