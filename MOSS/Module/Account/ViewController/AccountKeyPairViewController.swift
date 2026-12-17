//
//  AccountKeyPairViewController.swift
//  MOSS
//

import MossClientUI
import UIKit
import SnapKit
import NXNavigationExtension
import MossKit

class AccountKeyPairViewController: BaseViewController {

    private let offset = 24.0
    private let titleHeight = 44.0

    /// The account that was already logged in before sign-up, if any, which means this is a sign-up during an account switch
    private let oldUserAccount: UserAccount?
    private let userAccount: UserAccount
    /// - Parameters:
    ///   - userAccount: The newly registered account
    ///   - oldUserAccount: The account that was logged in before sign-up
    init(userAccount: UserAccount, oldUserAccount: UserAccount?) {
        self.userAccount = userAccount
        self.oldUserAccount = oldUserAccount
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: Life cycle

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .bgColorContainer
    }

    override func setupSubviews() {
        view.addSubview(nextButton)
        view.addSubview(titleContainer)
        titleContainer.addSubview(titleLabel)
        titleContainer.addSubview(subtitleLabel)
        view.addSubview(pubkeyContainer)
        pubkeyContainer.addSubview(pubkeyTitleLabel)
        pubkeyContainer.addSubview(pubkeySubtitleLabele)
        pubkeyContainer.addSubview(pubkeyCopyView)
        view.addSubview(prikeyContainer)
        prikeyContainer.addSubview(prikeyTitleLabel)
        prikeyContainer.addSubview(prikeySubtitleLabele)
        prikeyContainer.addSubview(prikeyCopyView)
    }

    override func buildConstaints() {
        nextButton.snp.makeConstraints { make in
            make.bottom.equalToSuperview().offset(-SAFE_AREA_INSETS.bottom - 24)
            make.centerX.equalToSuperview()
            make.width.equalToSuperview().offset(-18 * 2)
            make.height.equalTo(40)
        }
        // Title
        titleContainer.snp.makeConstraints { make in
            if let navigationBar = self.nx_navigationBar {
                make.top.equalTo(navigationBar.snp.bottom)
            }
            make.left.equalToSuperview().offset(offset)
            make.right.equalToSuperview().offset(-offset)
            make.height.equalTo(titleLabel.snp.height).priority(.low)
            make.height.greaterThanOrEqualTo(subtitleLabel.snp.height).offset(10)
        }
        titleLabel.snp.makeConstraints { make in
            make.top.left.right.equalToSuperview()
            make.height.equalTo(titleHeight)
        }
        subtitleLabel.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalTo(titleLabel.snp.bottom).offset(10)
            make.bottom.equalToSuperview().offset(-10)
        }
        buildKeyConstaints()
    }

    private func buildKeyConstaints() {
        // Public key
        pubkeyContainer.snp.makeConstraints { make in
            make.left.right.equalTo(titleContainer)
            make.top.equalTo(titleContainer.snp.bottom).offset(16)
            make.bottom.equalTo(pubkeyCopyView.snp.bottom).offset(8)
        }
        pubkeyTitleLabel.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalToSuperview().offset(10)
            make.height.equalTo(18)
        }
        pubkeySubtitleLabele.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalTo(pubkeyTitleLabel.snp.bottom).offset(16)
        }
        pubkeyCopyView.snp.makeConstraints { make in
            make.top.equalTo(pubkeySubtitleLabele.snp.bottom).offset(12)
            make.left.right.equalToSuperview()
            make.height.equalTo(titleHeight)
        }
        // Private key
        prikeyContainer.snp.makeConstraints { make in
            make.left.right.equalTo(titleContainer)
            make.top.equalTo(pubkeyContainer.snp.bottom).offset(16)
            make.bottom.equalTo(prikeyCopyView.snp.bottom).offset(8)
        }
        prikeyTitleLabel.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalToSuperview().offset(10)
            make.height.equalTo(18)
        }
        prikeySubtitleLabele.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalTo(prikeyTitleLabel.snp.bottom).offset(16)
        }
        prikeyCopyView.snp.makeConstraints { make in
            make.top.equalTo(prikeySubtitleLabele.snp.bottom).offset(12)
            make.left.right.equalToSuperview()
            make.height.equalTo(titleHeight)
        }
    }

    // MARK: Action

    /// Go to the app home page
    @objc private func keyPairNextButtonAction() {
        if let oldUserAccount {
            // Switch account
            accountService?.finishSwitchAccountSignup(oldUserAccount: oldUserAccount, userAccount: userAccount)
        } else {
            accountService?.finishSignUp(with: userAccount)
        }
    }

    // MARK: Subview

    lazy var titleContainer: UIView = {
        let view = UIView()
        return view
    }()
    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.pingFangSemibold(ofSize: .headlineSmall)
        let userName = (userAccount.metadata?.userName ?? "")
        label.text = "sign_up_welcome_page_welcome".localized + ", " + userName
        label.textColor = .textColorPrimary
        label.numberOfLines = 1
        label.lineBreakMode = .byTruncatingTail
        return label
    }()
    lazy var subtitleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.pingFangRegular(ofSize: .bodyMedium)
        label.text = "sign_up_welcome_page_desc".localized
        label.textColor = .textColorPrimary
        label.numberOfLines = 0
        return label
    }()
    lazy var pubkeyContainer: UIView = {
        let view = UIView()
        return view
    }()
    lazy var pubkeyTitleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.pingFangRegular(ofSize: .titleSmall)
        label.text = "sign_up_public_key_title".localized
        label.textColor = .textColorDisabled
        return label
    }()
    lazy var pubkeySubtitleLabele: UILabel = {
        let label = UILabel()
        label.font = UIFont.pingFangRegular(ofSize: .titleSmall)
        label.text = "sign_up_public_key_description".localized
        label.textColor = .textColorPrimary
        label.numberOfLines = 0
        return label
    }()
    lazy var pubkeyCopyView: KeyPairCopyView = {
        let view = KeyPairCopyView(keyPair: userAccount.keyPair, viewType: .public)
        return view
    }()

    lazy var prikeyContainer: UIView = {
        let view = UIView()
        return view
    }()
    lazy var prikeyTitleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.pingFangRegular(ofSize: .titleSmall)
        label.text = "sign_up_private_key_title".localized
        label.textColor = .textColorDisabled
        return label
    }()
    lazy var prikeySubtitleLabele: UILabel = {
        let label = UILabel()
        label.font = UIFont.pingFangRegular(ofSize: .titleSmall)
        label.text = "sign_up_private_key_description".localized
        label.textColor = .textColorPrimary
        label.numberOfLines = 0
        return label
    }()
    lazy var prikeyCopyView: KeyPairCopyView = {
        let view = KeyPairCopyView(keyPair: userAccount.keyPair, viewType: .private)
        return view
    }()
    lazy var nextButton: CustomButton = {
        let button = AccountBaseUI.nextButton()
        button.titleText = "sign_up_next_button".localized
        button.addTarget(self, action: #selector(keyPairNextButtonAction), for: .touchUpInside)
        return button
    }()
}

extension AccountKeyPairViewController: NXNavigationTransitionDelegate {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return nil
    }

    override var nx_translucentNavigationBar: Bool {
        return true
    }

    /// Forbid back gesture action
    func nx_navigationTransition(_ transitionViewController: UIViewController, navigationBackAction action: NXNavigationBackAction) -> Bool {
        return false
    }
}
