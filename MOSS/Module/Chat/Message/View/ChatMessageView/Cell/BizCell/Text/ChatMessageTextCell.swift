//
//  ChatMessageTextCell.swift
//  MOSS
//

import MossClientUI
import UIKit
import SnapKit

class ChatMessageTextCell: ChatMessageBaseCell {

    var textModel: MessageTextModel? {
        return cellModel as? MessageTextModel
    }

    // MARK: Public

    public func textViewCopy() {
        let selectedtRange = textView.textView.selectedTextRange
        if let selectedtRange, selectedtRange.isEmpty == false {
            let selectedText = textView.textView.text(in: selectedtRange)
            UIPasteboard.general.string = selectedText
        } else {
            let text = textView.textView.text
            UIPasteboard.general.string = text
        }
        MSAlert.showCopiedToast()
        textView.textViewUnselectAll()
    }

    public func textViewUnselectAll() {
        textView.textViewUnselectAll()
    }

    public func textViewSelectAll() {
        textView.textViewSelectAll()
    }

    // MARK: Update

    override func prepareForReuse() {
        super.prepareForReuse()
        textView.prepareForReuse()
    }

    override func updateUI() {
        super.updateUI()
        let ownerSelf = cellModel?.ownerType == .`self`
        angleView.image = ownerSelf ? .messageAngleSelf : .messageAngleOther
        textBackView.backgroundColor = ownerSelf ? .brand7 : .bgColorContainer
        textView.textColor = ownerSelf ? .black90 : .textColorPrimary
        textView.attrText = textModel?.cellAttrText
        textView.text = textModel?.text
        textView.moreTextRange = textModel?.moreTextRange
        textView.updateText()
        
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

    override var shouldAddDoubleTap: Bool {
        return true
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
    lazy var textView: ChatMessageTextView = {
        let textView = ChatMessageTextView()
        textView.selectRangeBlock = { [weak self] range in
            guard let self else { return }
            delegate?.textMessageDidSelect(cell: self, selectRange: range)
        }
        textView.selectAllBlock = { [weak self] in
            guard let self else { return }
            delegate?.textMessageDidSelectAll(cell: self)
        }
        textView.doubleTapAction = { [weak self] in
            guard let self else { return }
            delegate?.messageCellDidDoubleTapped(cell: self)
        }
        textView.tapAction = { [weak self] showMore in
            guard let self else { return }
            if showMore {
                delegate?.messageCellDidDoubleTapped(cell: self)
            } else {
                delegate?.messageCellDidTapped(cell: self)
            }
        }
        return textView
    }()

}
