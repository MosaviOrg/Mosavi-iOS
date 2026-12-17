//
//  AccountLoginViewController.swift
//  MOSS
//

import MossClientUI
import Combine
import MossKit
import SnapKit
import UIKit
import YYText

struct AccountVCConfig {
    var currentUserAccount: UserAccount?
}

class AccountLoginViewController: BaseViewController {

    var viewModel = AccountLoginViewModel()

    private let offset = 24.0
    private let textOffset = 16.0
    private let textViewHeight = 86.0

    // MARK: State

    enum LoginKeyState {
        case none
        case valid
        case invalid
    }

    private var inputText: String? {
        didSet {
            self.viewModel.inputText = inputText
            if isEmptyString(inputText) {
                loginKeyState = .none
            } else if let inputText {
                let hexValid = inputText.isValidPrivateHex
                let nsecValid = inputText.isValidNsec
                if hexValid || nsecValid {
                    loginKeyState = .valid
                } else {
                    loginKeyState = .invalid
                }
            }
        }
    }

    private(set) var loginKeyState: LoginKeyState = .none {
        didSet {
            refreshUI()
        }
    }

    /// Holds the account that is currently logged in, if any, which means this is a switch-account login
    var currentUserAccount: UserAccount? {
        return config.currentUserAccount
    }

    private let config: AccountVCConfig
    init(with config: AccountVCConfig) {
        self.config = config
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func refreshUI() {
        tipLabel.isHidden = loginKeyState == .none || loginKeyState == .valid
        nextButton.alpha = loginKeyState == .valid ? 1.0 : 0.3
    }

    // MARK: - Life cycle

    override func viewDidLoad() {
        super.viewDidLoad()

        loginKeyState = .none
        view.backgroundColor = .bgColorContainer
        let tap = UITapGestureRecognizer.gestureRecognizer { [weak self] _ in
            self?.textView.resignFirstResponder()
        }
        view.addGestureRecognizer(tap)
        setupViewModel()
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        protocolLabel.attributedText = AccountBaseUI.protocoloAttrStr()
    }

    override func setupSubviews() {
        view.addSubview(titleContainer)
        titleContainer.addSubview(titleLabel)
        titleContainer.addSubview(descLabel)
        view.addSubview(textView)
        view.addSubview(tipLabel)
        view.addSubview(pasteButton)
        view.addSubview(nextButton)
        view.addSubview(protocolLabel)
    }

    override func buildConstaints() {
        titleContainer.snp.makeConstraints { make in
            if let navigationBar = self.nx_navigationBar {
                make.top.equalTo(navigationBar.snp.bottom).offset(offset)
            }
            make.width.equalToSuperview().offset(-(offset * 2))
            make.centerX.equalToSuperview()
            make.height.equalTo(titleLabel.snp.height).offset(textOffset).priority(.low)
            make.height.greaterThanOrEqualTo(descLabel.snp.height).offset(textOffset)
        }
        titleLabel.snp.makeConstraints { make in
            make.top.left.right.equalToSuperview()
        }
        descLabel.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(textOffset)
            make.left.bottom.right.equalToSuperview()
        }
        textView.snp.makeConstraints { make in
            make.top.equalTo(titleContainer.snp.bottom).offset(8)
            make.centerX.equalToSuperview()
            make.width.equalTo(titleContainer)
            make.height.equalTo(textViewHeight)
        }
        tipLabel.snp.makeConstraints { make in
            make.top.equalTo(textView.snp.bottom)
            make.centerX.equalToSuperview()
            make.width.equalTo(textView)
            make.height.equalTo(26)
        }
        pasteButton.snp.makeConstraints { make in
            make.top.equalTo(tipLabel.snp.bottom)
            make.centerX.equalToSuperview()
            make.width.equalTo(200)
            make.height.equalTo(40)
        }
        nextButton.snp.makeConstraints { make in
            make.bottom.equalToSuperview().offset(-SAFE_AREA_INSETS.bottom - 24)
            make.centerX.equalToSuperview()
            make.width.equalToSuperview().offset(-18 * 2)
            make.height.equalTo(40)
        }
        protocolLabel.snp.makeConstraints { make in
            make.bottom.equalTo(nextButton.snp.top).offset(-8)
            make.width.equalTo(titleContainer)
            make.centerX.equalToSuperview()
            make.height.equalTo(40.0)
        }
    }

    // MARK: Login
    var loadingView: AccountLoginLoadingView?
    private func setupViewModel() {
        viewModel.loadingStatusChangedBlock = { [weak self] status in
            DispatchQueue.asyncMain { [weak self] in
                guard let self else { return }
                switch status {
                case .initialize:
                    if let loadingView {
                        loadingView.status = status
                        return
                    }
                    loadingView = AccountLoginLoadingView()
                    loadingView?.status = status
                    loadingView?.showInView(view: view)
                case .userDataFinish, .contactFinish, .chatFinish, .failed:
                    loadingView?.status = status
                }
            }
        }
    }

    // MARK: Subviews

    lazy var titleContainer: UIView = {
        let view = UIView()
        return view
    }()
    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.pingFangSemibold(ofSize: .headlineSmall)
        label.text = "sign_in_title".localized
        label.textColor = .textColorPrimary
        return label
    }()
    lazy var descLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.pingFangMedium(ofSize: .markMedium)
        label.text = "sign_in_private_key_description".localized
        label.textColor = .textColorPlaceholder
        return label
    }()
    lazy var textView: UITextView = {
        let textView = UITextView()
        textView.layer.cornerRadius = 6.0
        textView.backgroundColor = .bgColorSecondarycontainer
        textView.textContainerInset = UIEdgeInsets(top: 10, left: 8, bottom: 10, right: 8)
        textView.font = UIFont.pingFangRegular(ofSize: .bodyMedium)
        textView.textColor = .textColorPrimary
        textView.returnKeyType = .done
        textView.delegate = self
        return textView
    }()
    lazy var tipLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.pingFangRegular(ofSize: .bodySmall)
        label.text = "sign_in_invalid_key_value".localized
        label.textColor = .error6
        label.textAlignment = .center
        label.isHidden = loginKeyState != .valid
        return label
    }()
    lazy var pasteButton: CustomButton = {
        let button = CustomButton()
        button.titleText = "sign_in_paste_button".localized
        button.titleFont = .pingFangSemibold(ofSize: .markLarge)
        button.titleColor = .textColorPrimary
        button.cornerRadius = 4
        button.borderColor = .brand7
        button.borderWidth = 1
        button.titleLabel?.adjustsFontSizeToFitWidth = true
        button.addActionBlock { [weak self] _ in
            // Paste board content
            self?.textView.text = UIPasteboard.general.string
            self?.inputText = self?.textView.text
            self?.textView.resignFirstResponder()
        }
        return button
    }()
    lazy var nextButton: CustomButton = {
        let button = AccountBaseUI.nextButton()
        button.addTarget(self, action: #selector(nextButtonAction), for: .touchUpInside)
        return button
    }()
    lazy var protocolLabel: YYLabel = AccountBaseUI.protocolLabel()
}

// MARK: - Extension
extension AccountLoginViewController: UITextViewDelegate {
    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        if text == "\n" {
            textView.resignFirstResponder()
            return false
        }
        return true
    }
    func textViewDidChange(_ textView: UITextView) {
        let trimmedText = textView.text.trimmingCharacters(in: .whitespacesAndNewlines)
        textView.text = trimmedText
        inputText = trimmedText
    }
}

extension AccountLoginViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return nil
    }
}
