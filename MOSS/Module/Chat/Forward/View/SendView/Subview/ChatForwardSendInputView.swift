//
//  ChatForwardSendInputView.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

class ChatForwardSendInputView: BaseView {

    var inputText: String? {
        return inputField.text
    }

    override func setupSubviews() {
        addSubview(inputField)
    }

    override func buildConstraints() {
        inputField.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(12)
            make.bottom.equalToSuperview().offset(-8)
            make.left.equalToSuperview().offset(20)
            make.right.equalToSuperview().offset(-20)
        }
    }

    private lazy var inputField: UITextField = {
        let textField = UITextField()
        textField.backgroundColor = .bgColorContainer
        textField.layer.cornerRadius = 6
        textField.layer.masksToBounds = true
        textField.placeholder = "se_confirm_sheet_textfield_placeholder".localized
        textField.font = UIFont.pingFangRegular(ofSize: .titleMedium)
        textField.returnKeyType = .done
        textField.clearButtonMode = .whileEditing
        textField.delegate = self
        textField.kbMoving.enable = false

        let paddingView = UIView(frame: CGRect(x: 0, y: 0, width: 8, height: 44))
        textField.leftView = paddingView
        textField.leftViewMode = .always
        return textField
    }()
}

extension ChatForwardSendInputView: UITextFieldDelegate {
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        if string == "\n" {
            textField.resignFirstResponder()
            return false
        }
        return true
    }
}
