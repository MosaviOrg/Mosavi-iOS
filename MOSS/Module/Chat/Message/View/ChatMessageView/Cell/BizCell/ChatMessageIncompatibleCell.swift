//
//  ChatMessageIncompatibleCell.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit
import UIKit

class ChatMessageIncompatibleCell: ChatMessageBaseCell {
    // MARK: Update

    override func prepareForReuse() {
        super.prepareForReuse()
        textView.text = nil
    }

    var textModel: MessageIncompatibleModel? {
        return cellModel as? MessageIncompatibleModel
    }

    override func updateUI() {
        super.updateUI()
        let ownerSelf = cellModel?.ownerType == .`self`
        angleView.image = ownerSelf ? .messageAngleSelf : .messageAngleOther
        textBackView.backgroundColor = ownerSelf ? .brand7 : .bgColorContainer
        textView.textColor = ownerSelf ? .black90 : .textColorPrimary
        textView.text = textModel?.text

        textBackView.snp.remakeConstraints { make in
            make.top.bottom.equalToSuperview()
            if ownerSelf {
                make.left.equalToSuperview()
                make.right.equalToSuperview().inset(MessageCellBaseUI.Text.angleWidth)
            } else {
                make.right.equalToSuperview()
                make.left.equalToSuperview().offset(MessageCellBaseUI.Text.angleWidth)
            }
        }
        angleView.snp.remakeConstraints { make in
            if textModel?.showsMemberInfoView == true {
                make.top.equalToSuperview().offset(MessageCellBaseUI.Text.angleMinTopOffset)
            } else {
                make.top.equalToSuperview().offset(MessageCellBaseUI.Text.angleMaxTopOffset)
            }
            make.width.equalTo(MessageCellBaseUI.Text.angleWidth)
            if ownerSelf {
                make.left.equalTo(textBackView.snp.right)
            } else {
                make.right.equalTo(textBackView.snp.left)
            }
        }
        textView.snp.remakeConstraints { make in
            make.edges.equalToSuperview().inset(MessageCellBaseUI.Text.edgeInset)
        }
    }

    // MARK: UI
    override func setupSubviews() {
        super.setupSubviews()
        containerView.addSubview(textBackView)
        containerView.addSubview(angleView)
        textBackView.addSubview(textView)
    }

    override func buildConstraints() {
        super.buildConstraints()
        textBackView.snp.makeConstraints { make in
            make.left.top.bottom.equalToSuperview()
            make.right.equalToSuperview().inset(MessageCellBaseUI.Text.angleWidth)
        }
        angleView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(MessageCellBaseUI.Text.angleMaxTopOffset)
            make.width.equalTo(MessageCellBaseUI.Text.angleWidth)
            make.left.equalTo(textBackView.snp.right)
        }
        textView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    lazy var textBackView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 4.0
        return view
    }()
    lazy var angleView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .center
        return imageView
    }()
    lazy var textView: MessageTextView = {
        let textView = MessageTextView()
        textView.backgroundColor = .clear
        textView.textContainerInset = .zero
        textView.isEditable = false
        textView.isScrollEnabled = false
        textView.kbMoving.enable = false
        textView.textDragInteraction?.isEnabled = false
        textView.textColor = .black90
        textView.font = CHAT_TEXT_FONT
        textView.tintColor = .friend3

        return textView
    }()

}
