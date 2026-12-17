//
//  ContactConfirmAliasCell.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import UIKit
import SnapKit

class ContactConfirmAliasCell: BaseTableViewCell {

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.backgroundColor = .bgColorContainer
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    var alias: String? {
        didSet {
            textField.text = alias
        }
    }

    // MARK: UI
    override func setupSubviews() {
        contentView.addSubview(backView)
        backView.addSubview(textField)
    }

    override func buildConstraints() {
        backView.snp.makeConstraints { make in
            make.horizontalEdges.equalToSuperview().inset(ContactConfirmBaseUI.contentLROffset)
            make.height.equalToSuperview()
            make.center.equalToSuperview()
        }
        textField.snp.makeConstraints { make in
            make.horizontalEdges.equalToSuperview().inset(8)
            make.verticalEdges.equalToSuperview().inset(10)
            make.center.equalToSuperview()
        }
    }

    lazy var backView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 6.0
        view.backgroundColor = .bgColorSecondarycontainer
        return view
    }()

    lazy var textField: UITextField = {
        let textField = UITextField()
        textField.backgroundColor = .clear
        textField.font = UIFont.pingFangSemibold(ofSize: .titleLarge)
        textField.textColor = .textColorPrimary
        textField.delegate = self
        textField.returnKeyType = .done
        return textField
    }()
}

extension ContactConfirmAliasCell: UITextFieldDelegate {
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        if string == "\n" {
            textField.resignFirstResponder()
            return false
        }
        guard let currentText = textField.text else {
            return true
        }
        if let stringRange = Range(range, in: currentText) {
            var newText = currentText.replacingCharacters(in: stringRange, with: string)
            if newText.count > UserNameMaxLength {
                // Adjust text below UserNameMaxLength
                let endIndex = newText.index(newText.startIndex, offsetBy: UserNameMaxLength)
                newText = String(newText[..<endIndex])
                textField.text = newText
                return false
            }
        }
        return true
    }
}
