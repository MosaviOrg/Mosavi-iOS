//
//  ChatRemarkInputView.swift
//  MOSS
//

import MossClientUI
import UIKit
import SnapKit
import SDWebImage
import MossKit

class ChatRemarkInputView: BaseView {
    struct Configuration {
        let avatarURL: URL?
        let avatarPlaceholder: UIImage?
        let text: String?
        let placeholder: String
        let maxLength: Int
    }

    private let config: Configuration
    init(config: Configuration) {
        self.config = config
        super.init(frame: .zero)
        updateUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func updateUI() {
        avatarImageView.sd_setImage(with: config.avatarURL, placeholderImage: config.avatarPlaceholder)
        textField.text = config.text
        textField.attributedPlaceholder = NSAttributedString(
            string: config.placeholder,
            attributes: [
                .font: UIFont.pingFangRegular(ofSize: .titleMedium),
                .foregroundColor: UIColor.textColorPlaceholder
            ]
        )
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

extension ChatRemarkInputView: UITextFieldDelegate {
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        if string == "\n" {
            textField.resignFirstResponder()
            return false
        }
        guard let currentText = textField.text else {
            return true
        }
        guard let stringRange = Range(range, in: currentText) else {
            return true
        }
        var newText = currentText.replacingCharacters(in: stringRange, with: string)
        if newText.count > config.maxLength {
            let endIndex = newText.index(newText.startIndex, offsetBy: config.maxLength)
            newText = String(newText[..<endIndex])
            textField.text = newText
            return false
        }
        return true
    }
}
