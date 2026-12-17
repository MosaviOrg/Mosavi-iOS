//
//  ContactSendRequestViewController.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import UIKit
import SnapKit
import MossKit

class ContactSendRequestViewController: BaseViewController {

    let pubkey: String
    let userEntity: UserMetadataEntity?
    init(pubkey: String) {
        self.pubkey = pubkey
        self.userEntity = UserMetadataOpr.shared.find(pubkey: pubkey)
        super.init(nibName: nil, bundle: nil)
    }

    init(userEntity: UserMetadataEntity) {
        self.pubkey = userEntity.pubkey
        self.userEntity = userEntity
        super.init(nibName: nil, bundle: nil)
    }

    private init() {
        fatalError("init() has not been implemented")
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .bgColorContainer
        navigationItem.title = "send_request_title".localized
        setupDefaultContent()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()

        let contentHeight = scrollView.height - scrollView.adjustedContentInset.bottom
        scrollView.contentSize = CGSize(width: scrollView.width, height: contentHeight + 1.0)
    }

    private func setupDefaultContent() {
        guard let name = AccountServiceInstance()?.userAccount?.metadata?.userName else {
            return
        }
        contentTextView.text = "send_request_input_desc".localized + " " + name
        aliasTextField.text = userEntity?.alias
    }

    // MARK: UI
    override func setupSubviews() {
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        contentView.addSubview(contentLabel)
        contentView.addSubview(contentTextView)
        scrollView.addSubview(aliasView)
        aliasView.addSubview(aliasLabel)
        aliasView.addSubview(aliasTextFiledBackView)
        aliasTextFiledBackView.addSubview(aliasTextField)
        scrollView.addSubview(sendButton)
    }

    override func buildConstaints() {
        guard let nx_navigationBar else { return }
        scrollView.snp.makeConstraints { make in
            make.top.equalTo(nx_navigationBar.snp.bottom)
            make.left.right.bottom.equalToSuperview()
        }
        contentView.snp.makeConstraints { make in
            make.top.width.equalToSuperview()
            make.bottom.equalTo(contentTextView).offset(18)
        }
        contentLabel.snp.makeConstraints { make in
            make.horizontalEdges.equalToSuperview().inset(24)
            make.top.equalToSuperview().offset(10)
        }
        contentTextView.snp.makeConstraints { make in
            make.horizontalEdges.equalToSuperview().inset(16)
            make.top.equalTo(contentLabel.snp.bottom).offset(4)
            make.height.equalTo(120)
        }
        aliasView.snp.makeConstraints { make in
            make.width.equalToSuperview()
            make.top.equalTo(contentView.snp.bottom)
            make.bottom.equalTo(aliasTextField).offset(10)
        }
        aliasLabel.snp.makeConstraints { make in
            make.horizontalEdges.equalToSuperview().inset(24)
            make.top.equalToSuperview().offset(10)
        }
        aliasTextFiledBackView.snp.makeConstraints { make in
            make.horizontalEdges.equalToSuperview().inset(16)
            make.top.equalTo(aliasLabel.snp.bottom)
            make.height.equalTo(48)
        }
        aliasTextField.snp.makeConstraints { make in
            make.horizontalEdges.equalToSuperview().inset(8)
            make.verticalEdges.equalToSuperview().inset(10)
            make.center.equalToSuperview()
        }
        sendButton.snp.makeConstraints { make in
            make.top.equalTo(aliasView.snp.bottom).offset(50)
            make.left.equalTo(16)
            make.width.equalTo(contentTextView)
            make.height.equalTo(40)
        }
    }

    lazy var scrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.showsVerticalScrollIndicator = false
        scrollView.showsHorizontalScrollIndicator = false
        let tap = UITapGestureRecognizer.gestureRecognizer { [weak self] _ in
            self?.view.endEditing(true)
        }
        scrollView.addGestureRecognizer(tap)
        return scrollView
    }()
    lazy var contentView: UIView = {
        return UIView()
    }()
    lazy var contentLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleSmall)
        label.textColor = .textColorDisabled
        label.text = "send_request_input_title".localized
        return label
    }()
    lazy var contentTextView: UITextView = {
        let textView = UITextView()
        textView.layer.cornerRadius = 6.0
        textView.backgroundColor = .bgColorSecondarycontainer
        textView.textContainerInset = UIEdgeInsets(top: 10, left: 8, bottom: 10, right: 8)
        textView.font = UIFont.pingFangRegular(ofSize: .bodyMedium)
        textView.textColor = .textColorPrimary
        return textView
    }()
    lazy var aliasView: UIView = {
        return UIView()
    }()
    lazy var aliasLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleSmall)
        label.textColor = .textColorDisabled
        label.text = "alias_title".localized
        return label
    }()
    lazy var aliasTextFiledBackView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 6.0
        view.backgroundColor = .bgColorSecondarycontainer
        return view
    }()
    lazy var aliasTextField: UITextField = {
        let textField = UITextField()
        textField.backgroundColor = .clear
        textField.font = UIFont.pingFangSemibold(ofSize: .titleLarge)
        textField.textColor = .textColorPrimary
        textField.delegate = self
        textField.returnKeyType = .done
        textField.kbMoving.kbMovingView = scrollView
        return textField
    }()
    lazy var sendButton: CustomButton = {
        let button = CustomButton()
        button.layer.cornerRadius = 4.0
        button.backgroundColor = .brand7
        button.titleText = "send_request_send_button".localized
        button.titleFont = .pingFangSemibold(ofSize: .markLarge)
        button.titleColor = .white100
        button.addTarget(self, action: #selector(sendButtonAction), for: .touchUpInside)
        return button
    }()
}

extension ContactSendRequestViewController: UITextFieldDelegate {
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        if string == "\n" {
            textField.resignFirstResponder()
            return false
        }
        guard let currentText = textField.text else {
            return true
        }
        if let stringRange = Range(range, in: currentText) {
            let newText = currentText.replacingCharacters(in: stringRange, with: string)
            return newText.count <= UserNameMaxLength
        }
        return false
    }
}

extension ContactSendRequestViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorContainer
    }
}
