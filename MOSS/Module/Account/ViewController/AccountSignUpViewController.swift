//
//  AccountSignUpViewController.swift
//  MOSS
//

import MossClientUI
import UIKit
import SnapKit
import YYText
import Combine
import AlertToast
import MossKit
import MossClientNet

class AccountSignUpViewController: BaseViewController {

    var viewModel = AccountSignUpViewModel()

    // MARK: Observer
    var userNameCancellable: AnyCancellable?
    func addObserver() {
        userNameCancellable = viewModel.$inputUserName
            .removeDuplicates()
            .sink { [weak self] str in
                guard let self else { return }
                let userNameValid = !isEmptyString(str)
                self.viewModel.userNameValid = userNameValid
                self.nextButton.alpha = userNameValid ? 1.0 : 0.3
            }
    }

    /// Holds the account that is currently logged in, if any, which means this is a switch-account sign-up
    private var currentUserAccount: UserAccount?

    init(with config: AccountVCConfig) {
        super.init(nibName: nil, bundle: nil)
        self.currentUserAccount = config.currentUserAccount
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: Life cycle

    deinit {
        userNameCancellable?.cancel()
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .bgColorContainer
        let tap = UITapGestureRecognizer.gestureRecognizer { [weak self] _ in
            self?.view.endEditing(true)
        }
        view.addGestureRecognizer(tap)
        addObserver()
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        protocolLabel.attributedText = AccountBaseUI.protocoloAttrStr()
    }

    override func setupSubviews() {
        view.addSubview(titleLabel)
        view.addSubview(avatarImageView)
        avatarImageView.addSubview(avatarIcon)
        view.addSubview(infoView)
        view.addSubview(protocolLabel)
        view.addSubview(nextButton)
    }

    override func buildConstaints() {
        titleLabel.snp.makeConstraints { make in
            if let navigationBar = self.nx_navigationBar {
                make.top.equalTo(navigationBar.snp.bottom).offset(48)
            }
            make.width.centerX.equalToSuperview()
            make.height.equalTo(44)
        }
        avatarImageView.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(18)
            make.centerX.equalToSuperview()
            make.width.height.equalTo(64)
        }
        avatarIcon.snp.makeConstraints { make in
            make.width.height.equalTo(20.0)
            make.right.bottom.equalToSuperview()
        }
        infoView.snp.makeConstraints { make in
            make.top.equalTo(avatarImageView.snp.bottom).offset(30)
            make.centerX.equalToSuperview()
            make.width.equalToSuperview().offset(-30 * 2)
            make.bottom.equalTo(protocolLabel.snp.top)
        }
        nextButton.snp.makeConstraints { make in
            make.bottom.equalToSuperview().inset(SAFE_AREA_INSETS.bottom + 24.0)
            make.centerX.equalToSuperview()
            make.width.equalToSuperview().offset(-18 * 2)
            make.height.equalTo(40)
        }
        protocolLabel.snp.makeConstraints { make in
            make.bottom.equalTo(nextButton.snp.top).offset(-10)
            make.centerX.equalToSuperview()
            make.width.equalToSuperview().offset(-24 * 2)
            make.height.equalTo(40.0)
        }
    }

    // MARK: Signup
    private var sheetVC: PhotoSelectSheetViewController?
    private var loadingView: AccountSignupLoadingView?
    private var loadingStatus: AccountSignupLoadingStatus = .loading {
        didSet {
            switch loadingStatus {
            case .loading:
                if let loadingView {
                    loadingView.status = loadingStatus
                    return
                }
                loadingView = AccountSignupLoadingView()
                loadingView?.status = loadingStatus
                loadingView?.showInView(view: view)
            case .succeed:
                loadingView?.dismiss()
                loadingView = nil
            case .failed:
                loadingView?.dismiss()
                loadingView = nil
            }
        }
    }

    @objc private func showSheetController() {
        var config = PhotoSelectSheetViewController.Configuration.default()
        config.fromViewController = self
        config.enableTakePhoto = true
        config.enableAlbum = true
        config.targetImageSize = ImageEditPreviewViewController.TargetImageSize.avatar.size
        let sheetVC = PhotoSelectSheetViewController(config: config)
        sheetVC.delegate = self
        self.sheetVC = sheetVC
        self.present(sheetVC, animated: true)
    }

    @objc private func signUpNextButtonAction() {
        AccountILog("SignUp next")
        guard NetworkTool.isReachability(showToast: true) else {
            return
        }
        guard viewModel.userNameValid else { return }
        /* Check for sensitive words */
        guard verifySensitiveContent(viewModel.inputUserName) else {
            MSAlert.showToast(title: "universal_name_cannot_contain_mosavi".localized)
            return
        }
        self.loadingStatus = .loading
        AccountManager.shared.beforeSwitchAccount()
        Task { [self] in
            await viewModel.finishSignUp { [weak self] result in
                DispatchQueue.asyncMain { [weak self] in
                    guard let self else { return }
                    switch result {
                    case .success(let userAccount):
                        AccountILog("SignUp next success userAccount: \(userAccount)")
                        Task { @MainActor [weak self] in
                            guard let self else { return }
                            do {
                                try await signUpSuccessAction(with: userAccount)
                                loadingStatus = .succeed
                            } catch {
                                AccountELog("Switch account signup failed error: \(error)")
                                loadingStatus = .failed
                                error.showApiErrorToast()
                                signupFailedAction()
                            }
                        }
                    case .failure(let error):
                        AccountELog("SignUp next failed error: \(error)")
                        self.loadingStatus = .failed
                        MSAlert.showToast(title: error.alertDescription)
                        self.signupFailedAction()
                    }
                }
            }
        }
    }

    /// Sign-up succeeded; go to the next page and save the account
    private func signUpSuccessAction(with userAccount: UserAccount) async throws {
        guard let navigationController = self.navigationController else { return }
        if let currentUserAccount {
            // Switch account
            try await accountService?.switchAccountSignup(
                oldUserAccount: currentUserAccount,
                userAccount: userAccount
            )
        } else {
            accountService?.signup(with: userAccount)
        }
        let keyPairVC = AccountKeyPairViewController(userAccount: userAccount, oldUserAccount: currentUserAccount)
        navigationController.pushViewController(keyPairVC, animated: true)
    }

    private func signupFailedAction() {
        // Account switch failed; log in again
        AccountManager.shared.failedSwitchAccount()
    }

    // MARK: Subview
    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.text = "sign_up_page_title".localized
        label.textColor = .textColorPrimary
        label.font = .pingFangMedium(ofSize: 21)
        label.textAlignment = .center
        return label
    }()
    lazy var avatarImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.image = .defaultAvatar
        imageView.isUserInteractionEnabled = true
        imageView.layer.cornerRadius = 4
        imageView.layer.masksToBounds = true
        let tap = UITapGestureRecognizer(target: self, action: #selector(showSheetController))
        imageView.addGestureRecognizer(tap)
        return imageView
    }()
    lazy var avatarIcon: UIImageView = {
        let imageView = UIImageView(image: .avatarCamera20)
        return imageView
    }()
    lazy var infoView: AccountSignUpInfoView = {
        let view = AccountSignUpInfoView(viewModel: viewModel)
        return view
    }()
    lazy var nextButton: CustomButton = {
        let button = AccountBaseUI.nextButton()
        button.titleText = "sign_up_button_create".localized
        button.addTarget(self, action: #selector(signUpNextButtonAction), for: .touchUpInside)
        return button
    }()
    lazy var protocolLabel: YYLabel = AccountBaseUI.protocolLabel()
}

// MARK: - Externsion
extension AccountSignUpViewController: PhotoSelectSheetViewControllerDelegate {
    func didSelectedImage(_ image: UIImage) {
        self.avatarImageView.image = image
        self.viewModel.updateAvatarImage(image: image)
    }
}

extension AccountSignUpViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .clear
    }
}
