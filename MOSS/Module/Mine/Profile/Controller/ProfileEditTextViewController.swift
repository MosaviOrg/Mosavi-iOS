//
//  ProfileEditTextViewController.swift
//  MOSS
//

import MossClientUI
import MossClientCore
import UIKit
import NXNavigationExtension
import SnapKit
import MossKit
import MossClientNet

typealias ProfileEditTextViewDoneBlock = ((String) -> Void)

/// Profile: text editing page (nickname, bio, region)
class ProfileEditTextViewController: BaseViewController {

    public var doneBlock: ProfileEditTextViewDoneBlock?
    public var maxLength: Int = Int.max

    /// Whether to validate the text; false by default
    public var enableTextCheck: Bool = false {
        didSet {
            checkTip.isHidden = !enableTextCheck
        }
    }
    public var textCheckTipString: String? {
        didSet {
            checkTip.text = textCheckTipString
        }
    }
    /// Whether return is allowed; false by default
    public var enableTextReturn: Bool = false

    private let titleStr: String?
    private let oldTextStr: String?

    init(titleStr: String?, oldTextStr: String?) {
        self.titleStr = titleStr
        self.oldTextStr = oldTextStr
        super.init(nibName: nil, bundle: nil)
        self.modalPresentationStyle = .fullScreen
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        MSLogger.info("ProfileEditTextViewController deinit")
    }

    // MARK: Life cycle
    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .bgColorContainer
        navigationBar.title = titleStr
        textView.text = oldTextStr
        textCheckTipString = "profile_set_name_error".localized
        updateTextCheck()
    }

    override func setupSubviews() {
        view.addSubview(navigationBar)
        view.addSubview(textView)
        view.addSubview(checkTip)
    }

    override func buildConstaints() {
        navigationBar.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalToSuperview().offset(SAFE_AREA_INSETS.top)
            make.height.equalTo(NAVI_BAR_HEIGHT)
        }
        textView.snp.makeConstraints { make in
            make.top.equalTo(navigationBar.snp.bottom).offset(8)
            make.left.equalToSuperview().offset(16)
            make.right.equalToSuperview().offset(-16)
            make.height.equalTo(240)
        }
        checkTip.snp.makeConstraints { make in
            make.top.equalTo(textView.snp.bottom).offset(16)
            make.centerX.equalToSuperview()
        }
    }

    private func updateTextCheck() {
        navigationBar.doneButton.isEnabled = enableTextCheck ? !isEmptyString(textView.text) : true
        navigationBar.doneButton.alpha = navigationBar.doneButton.isEnabled ? 1.0 : 0.3
        checkTip.isHidden = navigationBar.doneButton.isEnabled
    }

    // MARK: Subview
    lazy var navigationBar: NavigationBar = {
        let bar = NavigationBar()
        bar.separatorLine.isHidden = true
        bar.cancelButton.addActionBlock { [weak self] _ in
            self?.dismiss(animated: true)
        }
        bar.doneButton.addActionBlock { [weak self] _ in
            guard let self else { return }
            guard navigationBar.doneButton.isEnabled else { return }
            if NetworkTool.isReachability(showToast: true) {
                // Trim leading and trailing whitespace
                doneBlock?(textView.text.trimmed)
            }
        }
        return bar
    }()
    lazy var textView: UITextView = {
        let textView = UITextView()
        textView.layer.cornerRadius = 6.0
        textView.backgroundColor = .bgColorSecondarycontainer
        textView.textContainerInset = UIEdgeInsets(top: 10, left: 8, bottom: 10, right: 8)
        textView.font = UIFont.pingFangRegular(ofSize: .bodyMedium)
        textView.textColor = .textColorPrimary
        textView.delegate = self
        textView.returnKeyType = .done
        return textView
    }()
    lazy var checkTip: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .bodySmall)
        label.textColor = .error6
        return label
    }()
}

// MARK: - Extension
extension ProfileEditTextViewController: UITextViewDelegate {
    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        if !enableTextReturn && text == "\n" {
            textView.resignFirstResponder()
            return false
        }
        // Limit the maximum length
        var resultText = (textView.text as NSString).replacingCharacters(in: range, with: text)
        if resultText.count > maxLength {
            resultText = String(resultText.prefix(maxLength))
            textView.text = resultText
            return false
        }
        return true
    }
    func textViewDidChange(_ textView: UITextView) {
        // Extra guard to ensure the text length does not exceed the limit
        if let text = textView.text, text.count > maxLength {
            textView.text = String(text.prefix(maxLength))
        }
        updateTextCheck()
    }
}
