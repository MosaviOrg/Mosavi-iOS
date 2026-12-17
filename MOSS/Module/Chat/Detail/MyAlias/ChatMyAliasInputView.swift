//
//  ChatMyAliasInputView.swift
//  MOSS
//

import MossClientUI
import MossClientNet
import Foundation
import SnapKit

class ChatMyAliasInputView: BaseView {
    let avatarURL: URL?
    let oldAlias: String?
    init(avatarURL: URL?, oldAlias: String?) {
        self.avatarURL = avatarURL
        self.oldAlias = oldAlias
        super.init(frame: .zero)
        updateUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func updateUI() {
        avatarImageView.sd_setImage(with: avatarURL, placeholderImage: .defaultAvatar)
        textField.text = oldAlias
    }

    // MARK: - Subview

    override func setupSubviews() {
        addSubview(topLine)
        addSubview(avatarImageView)
        addSubview(textField)
        addSubview(bottomLine)
    }

    override func buildConstraints() {
        topLine.snp.makeConstraints { make in
            make.top.left.right.equalToSuperview()
            make.height.equalTo(UIDevice.onePixel)
        }
        avatarImageView.snp.makeConstraints { make in
            make.width.height.equalTo(38.0)
            make.centerY.equalToSuperview()
            make.left.equalToSuperview().offset(5.0)
        }
        textField.snp.makeConstraints { make in
            make.left.equalTo(avatarImageView.snp.right).offset(12.0)
            make.right.equalToSuperview().inset(5.0)
            make.centerY.equalToSuperview()
        }
        bottomLine.snp.makeConstraints { make in
            make.left.bottom.right.equalToSuperview()
            make.height.equalTo(UIDevice.onePixel)
        }
    }

    lazy var topLine: UIView = {
        let view = UIView()
        view.backgroundColor = .componentStroke
        return view
    }()

    lazy var avatarImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.layer.cornerRadius = 4.0
        imageView.layer.masksToBounds = true
        return imageView
    }()

    lazy var textField: UITextField = {
        let textField = UITextField()
        textField.backgroundColor = .clear
        textField.font = .pingFangRegular(ofSize: .titleMedium)
        textField.textColor = .textColorPrimary
        textField.returnKeyType = .done
        textField.clearButtonMode = .whileEditing
        textField.delegate = self
        return textField
    }()

    lazy var bottomLine: UIView = {
        let view = UIView()
        view.backgroundColor = .componentStroke
        return view
    }()
}

extension ChatMyAliasInputView: UITextFieldDelegate {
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
