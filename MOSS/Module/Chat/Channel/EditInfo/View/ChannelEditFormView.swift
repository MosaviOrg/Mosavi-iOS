//
//  ChannelEditFormView.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import UIKit
import SnapKit
import MossKit

final class ChannelEditFormView: BaseView {
    private let descRowMinHeight: CGFloat = 54
    private let descRowMaxHeight: CGFloat = 152
    private var descRowHeightConstraint: Constraint?

    var onInputChanged: (() -> Void)?

    var channelName: String {
        nameTextField.text ?? ""
    }

    var channelIntroduction: String {
        descTextView.text ?? ""
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupSubviews()
        buildConstraints()
        refreshState()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func updateContent(name: String?, introduction: String?) {
        nameTextField.text = name
        descTextView.text = introduction
        refreshState()
    }

    func setEditingEnabled(_ enabled: Bool) {
        nameTextField.isEnabled = enabled
        nameTextField.textColor = .textColorPrimary
        descTextView.isEditable = enabled
        // Disable text selection in read-only mode, so a double tap does not trigger UITextView selection scrolling and shift the text upward.
        descTextView.isSelectable = enabled
        descTextView.textColor = .textColorPrimary
        descTextView.attributedPlaceholder = enabled ? introductionPlaceholder : nil
    }

    func refreshState() {
        refreshDescRowHeight()
    }

    override func setupSubviews() {
        addSubview(formTopLine)
        addSubview(nameRow)
        nameRow.addSubview(nameLabel)
        nameRow.addSubview(nameTextField)
        addSubview(nameBottomLine)
        addSubview(descRow)
        descRow.addSubview(descLabel)
        descRow.addSubview(descTextView)
        addSubview(descBottomLine)
    }

    override func buildConstraints() {
        formTopLine.snp.makeConstraints { make in
            make.left.top.right.equalToSuperview()
            make.height.equalTo(UIDevice.onePixel)
        }

        nameRow.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalTo(formTopLine.snp.bottom)
            make.height.equalTo(54)
        }
        nameLabel.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(5)
            make.centerY.equalToSuperview()
            make.width.equalTo(108)
        }
        nameTextField.snp.makeConstraints { make in
            make.left.equalTo(nameLabel.snp.right).offset(8)
            make.right.equalToSuperview().inset(5)
            make.centerY.equalToSuperview()
            make.height.equalTo(24)
        }
        nameBottomLine.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalTo(nameRow.snp.bottom)
            make.height.equalTo(UIDevice.onePixel)
        }

        descRow.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalTo(nameBottomLine.snp.bottom)
            descRowHeightConstraint = make.height.equalTo(descRowMinHeight).constraint
        }
        let descLabelWidth: CGFloat = 108
        let descLabelTopOffset = topOffsetForDescLabel(width: descLabelWidth)
        descLabel.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(5)
            make.top.equalToSuperview().offset(descLabelTopOffset)
            make.width.equalTo(descLabelWidth)
        }
        nameLabel.snp.makeConstraints { make in
            make.right.equalTo(descLabel.snp.right)
        }
        descTextView.snp.makeConstraints { make in
            make.left.equalTo(descLabel.snp.right).offset(8)
            make.right.equalToSuperview().inset(5)
            make.top.equalToSuperview().offset(16)
            make.bottom.equalToSuperview().inset(16)
        }
        descBottomLine.snp.makeConstraints { make in
            make.left.right.bottom.equalToSuperview()
            make.top.equalTo(descRow.snp.bottom)
            make.height.equalTo(UIDevice.onePixel)
        }
    }

    private func topOffsetForDescLabel(width: CGFloat) -> CGFloat {
        let defaultTopOffset: CGFloat = 16
        let font = UIFont.pingFangSemibold(ofSize: .titleMedium)

        let availableHeight = descRowMinHeight - defaultTopOffset
        let singleLineHeight = ceil(font.lineHeight)
        let singleLineWidth = ceil(((descLabel.text ?? "") as NSString).size(withAttributes: [.font: font]).width)
        let canDisplayInOneLine = singleLineWidth <= width && singleLineHeight <= availableHeight
        guard !canDisplayInOneLine else { return defaultTopOffset }

        let fittingHeight = ceil(descLabel.sizeThatFits(.init(width: width, height: .greatestFiniteMagnitude)).height)
        let displayHeight = min(fittingHeight, singleLineHeight * 2)
        return max(0, floor((descRowMinHeight - displayHeight) / 2))
    }

    private func refreshDescRowHeight() {
        let fittingWidth = descTextView.bounds.width > 0 ? descTextView.bounds.width : 208
        let fitting = descTextView.sizeThatFits(.init(width: fittingWidth, height: .greatestFiniteMagnitude))
        let rowHeight = max(descRowMinHeight, min(descRowMaxHeight, fitting.height + 32))
        descRowHeightConstraint?.update(offset: rowHeight)
        descTextView.isScrollEnabled = rowHeight >= descRowMaxHeight
    }

    @objc
    private func nameEditingChanged() {
        onInputChanged?()
    }

    private lazy var formTopLine: UIView = {
        let view = UIView()
        view.backgroundColor = .componentStroke
        return view
    }()

    private lazy var nameRow: UIView = UIView()

    private lazy var nameLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleMedium)
        label.textColor = .textColorPrimary
        label.textAlignment = .left
        label.numberOfLines = 2
        label.lineBreakMode = .byTruncatingTail
//        label.adjustsFontSizeToFitWidth = true
        label.text = "channel_create_channel_name_input_label".localized + "*"
        return label
    }()

    private lazy var nameTextField: UITextField = {
        let textField = UITextField()
        textField.backgroundColor = .clear
        textField.font = .pingFangRegular(ofSize: .titleMedium)
        textField.textColor = .textColorPrimary
        textField.attributedPlaceholder = .init(
            string: "channel_create_channel_name_input_hint".localized,
            attributes: [
                .font: UIFont.pingFangSemibold(ofSize: .titleMedium),
                .foregroundColor: UIColor.textColorPlaceholder
            ])
        textField.tintColor = .brand7
        textField.delegate = self
        textField.returnKeyType = .done
        textField.addTarget(self, action: #selector(nameEditingChanged), for: .editingChanged)
        return textField
    }()

    private lazy var nameBottomLine: UIView = {
        let view = UIView()
        view.backgroundColor = .componentStroke
        return view
    }()

    private lazy var descRow: UIView = UIView()

    private lazy var descLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleMedium)
        label.textColor = .textColorPrimary
        label.textAlignment = .left
        label.numberOfLines = 2
        label.lineBreakMode = .byTruncatingTail
//        label.adjustsFontSizeToFitWidth = true
        label.text = "channel_create_channel_desc_input_label".localized
        return label
    }()

    private lazy var descTextView: UITextView = {
        let textView = UITextView()
        textView.backgroundColor = .clear
        textView.font = .pingFangRegular(ofSize: .titleMedium)
        textView.textColor = .textColorPrimary
        textView.attributedPlaceholder = introductionPlaceholder
        textView.delegate = self
        textView.isScrollEnabled = false
        textView.textContainerInset = .zero
        textView.textContainer.lineFragmentPadding = 0
        return textView
    }()

    private lazy var introductionPlaceholder: NSAttributedString = {
        return .init(
            string: "channel_create_channel_desc_input_hint".localized,
            attributes: [
                .font: UIFont.pingFangSemibold(ofSize: .titleMedium),
                .foregroundColor: UIColor.textColorPlaceholder
            ]
        )
    }()

    private lazy var descBottomLine: UIView = {
        let view = UIView()
        view.backgroundColor = .componentStroke
        return view
    }()
}

extension ChannelEditFormView: UITextFieldDelegate {
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        if string == "\n" {
            textField.resignFirstResponder()
            return false
        }
        if string == " ", textField.text?.isEmpty ?? true {
            return false
        }
        guard let currentText = textField.text else { return true }
        guard let textRange = Range(range, in: currentText) else { return true }
        let next = currentText.replacingCharacters(in: textRange, with: string)
        return next.count <= ChannelInputLimit.nameMaxLength
    }
}

extension ChannelEditFormView: UITextViewDelegate {
    func textViewDidChange(_ textView: UITextView) {
        if textView.text.count > ChannelInputLimit.introductionMaxLength {
            textView.text = String(textView.text.prefix(ChannelInputLimit.introductionMaxLength))
        }
        refreshDescRowHeight()
        onInputChanged?()
    }
}
