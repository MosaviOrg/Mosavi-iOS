//
//  PubkeySearchNavigationBar.swift
//  MOSS
//

import UIKit
import SnapKit
import CombineCocoa
import Combine
import MossKit

class PubkeySearchNavigationBar: UIView {

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .bgColorPage
        setupSubviews()
        buildConstraints()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    var cancellableSet = Set<AnyCancellable>()
    deinit {
        cancellableSet.removeAll()
    }

    var textDidChangedBlock: ((String?) -> Void)?
    var searchDidReturnBlock: ((String?) -> Void)?
    var searchDidClearBlock: (() -> Void)?
    var searchText: String? {
        return textField.text
    }

    // MARK: - UI

    override func layoutSubviews() {
        super.layoutSubviews()
        let lrPadding = SearchBaseUI.Bar.searchLRPadding
        cancelButton.right = self.width - lrPadding * 2.0
        cancelButton.centerY = self.height / 2.0

        textField.height = SearchBaseUI.Bar.searchHeight
        textField.width = cancelButton.left - lrPadding * 2.0 - 4.0
        textField.left = lrPadding
        textField.centerY = self.height / 2.0
    }

    private func setupSubviews() {
        addSubview(textField)
        addSubview(cancelButton)
    }

    private func buildConstraints() {}

    lazy var textField: UITextField = {
        let textField = UITextField()
        textField.backgroundColor = .bgColorContainer
        textField.layer.cornerRadius = 4.0
        textField.clearButtonMode = .always
        textField.leftView = searchIconView
        textField.leftViewMode = .always
        let attributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.pingFangSemibold(ofSize: .titleMedium),
            .foregroundColor: UIColor.textColorSelect
        ]
        textField.attributedPlaceholder = NSAttributedString(
            string: "contacts_search_bar_desc".localized,
            attributes: attributes
        )
        textField.textColor = .textColorPrimary
        textField.font = .pingFangSemibold(ofSize: .titleMedium)
        textField.returnKeyType = .search
        textField.delegate = self
        textField.textPublisher.removeDuplicates().sink { [weak self] text in
            self?.textDidChangedBlock?(text)
        }.store(in: &cancellableSet)
        return textField
    }()

    lazy var searchIconView: UIView = {
        let padding = 4.0
        let iconWH = SearchBaseUI.Bar.backIconWH
        let view = UIView(frame: CGRect(x: 0, y: 0, width: iconWH + padding * 2.0, height: iconWH))
        view.backgroundColor = .clear
        let icon = UIImageView(frame: CGRect(x: padding, y: 0, width: iconWH, height: iconWH))
        icon.image = .contactSearch24
        view.addSubview(icon)
        return view
    }()

    lazy var cancelButton: CustomButton = {
        let button = CustomButton()
        button.titleFont = .pingFangSemibold(ofSize: .titleMedium)
        button.titleColor = .friend3
        button.titleText = "universal_cancel_button".localized
        button.sizeToFit()
        return button
    }()
}

extension PubkeySearchNavigationBar: UITextFieldDelegate {
    func textFieldShouldClear(_ textField: UITextField) -> Bool {
        self.searchDidClearBlock?()
        return true
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        self.searchDidReturnBlock?(textField.text)
        return false
    }
}
