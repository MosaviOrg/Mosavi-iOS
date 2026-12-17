//
//  GroupChatEditNameView.swift
//  MOSS
//

import MossClientUI
import SnapKit
import Combine

protocol GroupChatEditNameViewDelegate: AnyObject {
    func nameTextDidChanged(text: String?)
}

class GroupChatEditNameView: BaseView {

    weak var delegate: GroupChatEditNameViewDelegate?
    deinit {
        cancellable?.cancel()
    }

    override func setupSubviews() {
        addSubview(nameTopLine)
        addSubview(nameLabel)
        addSubview(nameTextField)
        addSubview(nameBottomLine)
    }

    override func buildConstraints() {
        nameTopLine.snp.makeConstraints { make in
            make.left.top.right.equalToSuperview()
            make.height.equalTo(UIDevice.onePixel)
        }
        nameLabel.snp.makeConstraints { make in
            make.left.equalTo(nameTopLine).offset(5)
            make.top.equalToSuperview().offset(12)
            make.bottom.equalToSuperview().inset(12)
            make.width.equalTo(nameLabel.intrinsicContentSize.width)
            make.height.equalTo(30.0)
        }
        nameTextField.snp.makeConstraints { make in
            make.left.equalTo(nameLabel.snp.right).offset(24)
            make.right.equalTo(nameTopLine).inset(5)
            make.centerY.equalTo(nameLabel)
        }
        nameBottomLine.snp.makeConstraints { make in
            make.left.right.bottom.equalToSuperview()
            make.height.equalTo(UIDevice.onePixel)
        }
    }

    // MARK: - Subview

    lazy var nameTopLine: UIView = {
        let view = UIView()
        view.backgroundColor = .componentStroke
        return view
    }()

    lazy var nameLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleMedium)
        label.textColor = .textColorPrimary
        label.text = "group_edit_info_group_name".localized + "* "
        return label
    }()

    private var cancellable: AnyCancellable?
    lazy var nameTextField: UITextField = {
        let textField = UITextField()
        textField.backgroundColor = .clear
        textField.font = .pingFangRegular(ofSize: .titleMedium)
        textField.textColor = .textColorPrimary
        textField.attributedPlaceholder = .init(
            string: "user_name_tips".localized,
            attributes: [
                .font: UIFont.pingFangRegular(ofSize: .titleMedium),
                .foregroundColor: UIColor.textColorPlaceholder
            ])
        textField.returnKeyType = .done
//        if configuration.enterFrom == .detailMember {
//            textField.isEnabled = false
//        }
        textField.delegate = self
        cancellable = textField.textPublisher
            .removeDuplicates()
            .sink { [weak self] text in
                self?.delegate?.nameTextDidChanged(text: text)
        }
        return textField
    }()

    lazy var nameBottomLine: UIView = {
        let view = UIView()
        view.backgroundColor = .componentStroke
        return view
    }()
}

extension GroupChatEditNameView: UITextFieldDelegate {
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        if string == "\n" {
            textField.resignFirstResponder()
            return false
        }

        if string == " " && (textField.text?.isEmpty ?? true) {
            return false
        }

        guard let currentText = textField.text else {
            return true
        }

        if let stringRange = Range(range, in: currentText) {
            var newText = currentText.replacingCharacters(in: stringRange, with: string)
            if newText.count > 32 {
                let endIndex = newText.index(newText.startIndex, offsetBy: 32)
                newText = String(newText[..<endIndex])
                textField.text = newText
                return false
            }
        }
        return true
    }
}
