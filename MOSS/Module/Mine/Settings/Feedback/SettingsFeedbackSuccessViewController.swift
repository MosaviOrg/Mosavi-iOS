//
//  SettingsFeedbackSuccessViewController.swift
//  MOSS
//

import MossClientUI
import MossKit
import MossClientNet

/// Page shown after feedback is submitted successfully
class SettingsFeedbackSuccessViewController: BaseViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .bgColorContainer
    }

    override func setupSubviews() {
        view.addSubview(navigationBar)
        view.addSubview(feedbackSuccessImage)
        view.addSubview(titleLabel)
        view.addSubview(contentLabel)
        view.addSubview(qaButton)
        view.addSubview(closeButton)
    }

    override func buildConstaints() {
        navigationBar.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalToSuperview().offset(SAFE_AREA_INSETS.top)
            make.height.equalTo(NAVI_BAR_HEIGHT)
        }
        feedbackSuccessImage.snp.makeConstraints { make in
            make.top.equalTo(navigationBar.snp.bottom).offset(32)
            make.centerX.equalToSuperview()
            make.width.equalTo(240)
            make.height.equalTo(208)
        }
        titleLabel.snp.makeConstraints { make in
            make.top.equalTo(feedbackSuccessImage.snp.bottom).offset(20)
            make.centerX.equalToSuperview()
            make.left.right.equalToSuperview().inset(16)
        }
        contentLabel.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(16)
            make.centerX.equalToSuperview()
            make.left.right.equalToSuperview().inset(64)
        }
        qaButton.snp.makeConstraints { make in
            make.top.equalTo(contentLabel.snp.bottom).offset(16)
            make.centerX.equalToSuperview()
            make.left.right.equalToSuperview().inset(16)
            make.height.equalTo(40)
        }
        closeButton.snp.makeConstraints { make in
            make.top.equalTo(qaButton.snp.bottom).offset(16)
            make.centerX.equalToSuperview()
        }
    }

    // MARK: - view
    lazy var navigationBar: NavigationBar = {
        let bar = NavigationBar()
        bar.title = "settings_feedback".localized
        bar.cancelButton.titleText = nil
        bar.cancelButton.image = .closeBlack24
        bar.cancelButton.addTarget(self, action: #selector(closeButtonTapped), for: .touchUpInside)
        bar.doneButton.isHidden = true
        return bar
    }()

    lazy var feedbackSuccessImage: UIImageView = {
        let imageView = UIImageView()
        imageView.image = .feedbackSuccess
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()

    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.text = "settings_feedback_submitted_successfully_tip_title".localized
        label.font = .pingFangSemibold(ofSize: .headlineSmall)
        label.textColor = .brand7
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()

    lazy var contentLabel: UILabel = {
        let label = UILabel()
        label.text = "settings_feedback_submitted_successfully_tip_content".localized
        label.font = .pingFangRegular(ofSize: .bodyMedium)
        label.textColor = .textColorPrimary
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()

    lazy var qaButton: CustomButton = {
        let button = CustomButton()
        button.titleText = "settings_faq_menu".localized
        button.backgroundColor = .brand7
        button.titleColor = .white
        button.titleLabel?.font = .pingFangSemibold(ofSize: .markLarge)
        button.addTarget(self, action: #selector(clickQaButton), for: .touchUpInside)
        return button
    }()

    lazy var closeButton: CustomButton = {
        let button = CustomButton()
        button.titleText = "universal_close_button".localized
        button.titleColor = .error6
        button.titleLabel?.font = .pingFangRegular(ofSize: .bodyLarge)
        button.addTarget(self, action: #selector(closeButtonTapped), for: .touchUpInside)
        return button
    }()

    // MARK: - action
    @objc func clickQaButton() {
        let lang = SettingsServiceInstance.appLanguage
        let baseUrl = NetworkTool.baseUrl
        let qaURL = "\(baseUrl)/QA/\(lang)"

        let configuration = WebViewManagerConfiguration(
            fromViewController: Responder.topViewController,
            urlString: qaURL
        )
        let manager = WebViewManager(with: configuration)
        manager.presentWebView()
    }

    @objc func closeButtonTapped() {
        self.navigationController?.dismiss(animated: true)
    }
}
