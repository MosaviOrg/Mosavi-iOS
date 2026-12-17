//
//  SearchBar.swift
//  MOSS
//

import MossClientUI
import UIKit
import SnapKit
import Combine
import CombineCocoa
import MossKit

struct SearchBarConfiguration {
    var initSearchText: String?
    var showBackButton: Bool = false

    init(initSearchText: String? = nil, showBackButton: Bool = false) {
        self.initSearchText = initSearchText
        self.showBackButton = showBackButton
    }

    static var `default`: SearchBarConfiguration {
        return SearchBarConfiguration()
    }
}

class SearchBar: BaseView {

    let config: SearchBarConfiguration
    init(config: SearchBarConfiguration = .default) {
        self.config = config
        super.init(frame: .zero)
        backgroundColor = .bgColorPage
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        cancellableSet.removeAll()
    }

    var searchDidBackBlock: (() -> Void)?
    var searchDidCancelBlock: (() -> Void)?
    var textDidChangedBlock: ((String?) -> Void)?
    var searchDidReturnBlock: ((String?) -> Void)?
    var searchDidClearBlock: (() -> Void)?
    var searchText: String? {
        return searchTextField.text
    }

    // MARK: Action

    @objc private func cancelButtonAction() {
        searchDidCancelBlock?()
    }

    // MARK: Subview

    override func setupSubviews() {
        addSubview(searchBackView)
        if config.showBackButton {
            searchBackView.addSubview(backButton)
        }
        searchBackView.addSubview(searchTextField)
        searchBackView.addSubview(cancelButton)
    }

    override func buildConstraints() {
        searchBackView.snp.makeConstraints { make in
            make.height.equalTo(SearchBaseUI.Bar.height)
            make.left.bottom.right.equalToSuperview()
        }
        if config.showBackButton {
            backButton.snp.makeConstraints { make in
                make.width.height.equalTo(SearchBaseUI.Bar.backIconWH)
                make.left.equalToSuperview().offset(SearchBaseUI.Bar.searchLRPadding)
                make.centerY.equalToSuperview()
            }
        }
        searchTextField.snp.makeConstraints { make in
            make.height.equalTo(SearchBaseUI.Bar.searchHeight)
            make.centerY.equalToSuperview()
            if config.showBackButton {
                make.left.equalTo(backButton.snp.right).offset(SearchBaseUI.Bar.searchLRPadding)
            } else {
                make.left.equalToSuperview().offset(SearchBaseUI.Bar.searchLRPadding)
            }
            make.right.equalTo(cancelButton.snp.left).offset(-SearchBaseUI.Bar.searchLRPadding)
        }
        cancelButton.snp.makeConstraints { make in
            make.right.equalToSuperview().inset(SearchBaseUI.Bar.searchLRPadding)
            make.centerY.equalToSuperview()
        }
    }

    lazy var searchBackView: UIView = {
        return UIView()
    }()

    lazy var backButton: CustomButton = {
        let button = CustomButton()
        button.image = .backBlack24
        button.isHidden = !config.showBackButton
        button.addActionBlock { [weak self] _ in
            guard let self else { return }
            searchDidBackBlock?()
        }
        return button
    }()

    var cancellableSet = Set<AnyCancellable>()
    lazy var searchTextField: UISearchTextField = {
        let textField = UISearchTextField()
        if let backView = textField.subviews.first?.subviews.first {
            backView.removeFromSuperview()
        }
        textField.borderStyle = .none
        textField.backgroundColor = .bgColorContainer
        textField.layer.cornerRadius = 4.0
        textField.clearButtonMode = .always
        var attrs: [NSAttributedString.Key: Any] = [:]
        attrs[.font] = UIFont.pingFangSemibold(ofSize: .titleMedium)
        attrs[.foregroundColor] = UIColor.textColorSelect
        textField.attributedPlaceholder = NSAttributedString(
            string: "universal_search".localized,
            attributes: attrs
        )
        textField.textColor = .textColorPrimary
        textField.font = .pingFangSemibold(ofSize: .titleMedium)
        textField.text = config.initSearchText
        textField.returnKeyType = .search
        textField.delegate = self
        textField.enablesReturnKeyAutomatically = true
        textField.textPublisher.removeDuplicates().sink { [weak self] text in
            self?.textDidChangedBlock?(text)
        }.store(in: &cancellableSet)
        return textField
    }()

    lazy var cancelButton: CustomButton = {
        let button = CustomButton()
        button.titleFont = .pingFangSemibold(ofSize: .titleMedium)
        button.titleColor = .friend3
        button.titleText = "universal_cancel_button".localized
        button.sizeToFit()
        button.addTarget(self, action: #selector(cancelButtonAction), for: .touchUpInside)
        return button
    }()
}

extension SearchBar: UISearchTextFieldDelegate {
    func textFieldShouldClear(_ textField: UITextField) -> Bool {
        searchDidClearBlock?()
        return true
    }

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        searchDidReturnBlock?(textField.text)
        return false
    }
}
