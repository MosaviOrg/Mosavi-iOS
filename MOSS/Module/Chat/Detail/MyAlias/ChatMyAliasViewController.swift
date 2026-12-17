//
//  GroupMyAliasViewController.swift
//  MOSS
//

import MossClientUI
import Foundation
import SnapKit
import MossKit

class ChatMyAliasViewController: BaseViewController {

    let context: ChatMyAliasContext

    init(context: ChatMyAliasContext) {
        self.context = context
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .bgColorContainer
        addKeyboardObserver()
        aliasView.textField.becomeFirstResponder()
    }

    // MARK: - Observer

    override func keyboardWillShow(notification: Notification) {
        guard let userInfo = notification.userInfo,
              let keyboardFrame = userInfo[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else {
            return
        }
        UIView.animate(withDuration: 0.25) {
            self.doneButton.snp.remakeConstraints { make in
                make.horizontalEdges.equalToSuperview().inset(18)
                make.bottom.equalToSuperview().inset(keyboardFrame.height + 12)
                make.height.equalTo(self.buttonHeight)
            }
            self.view.layoutIfNeeded()
        }
    }

    override func keyboardWillHide(notification: Notification) {
        UIView.animate(withDuration: 0.25) {
            self.doneButton.snp.remakeConstraints { make in
                make.horizontalEdges.equalToSuperview().inset(18)
                make.bottom.equalToSuperview().inset(SAFE_AREA_INSETS.bottom + self.buttonOffset)
                make.height.equalTo(self.buttonHeight)
            }
            self.view.layoutIfNeeded()
        }
    }

    // MARK: - UI

    private let lrPadding = 30.0
    private let buttonHeight = 40.0
    private let buttonOffset = 24.0

    override func setupSubviews() {
        view.addSubview(titleLabel)
        view.addSubview(descLabel)
        view.addSubview(aliasView)
        view.addSubview(doneButton)
    }

    override func buildConstaints() {
        guard let nx_navigationBar else { return }
        titleLabel.snp.makeConstraints { make in
            make.top.equalTo(nx_navigationBar.snp.bottom).offset(44.0)
            make.centerX.equalToSuperview()
            make.horizontalEdges.equalToSuperview().inset(lrPadding)
        }
        descLabel.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(2.0)
            make.centerX.equalToSuperview()
            make.width.equalTo(titleLabel)
        }
        aliasView.snp.makeConstraints { make in
            make.top.equalTo(descLabel.snp.bottom).offset(20.0)
            make.centerX.equalToSuperview()
            make.horizontalEdges.equalToSuperview().inset(lrPadding)
            make.height.equalTo(54.0)
        }
        doneButton.snp.makeConstraints { make in
            make.horizontalEdges.equalToSuperview().inset(18)
            make.height.equalTo(buttonHeight)
            make.bottom.equalToSuperview().inset(SAFE_AREA_INSETS.bottom + buttonOffset)
        }
    }

    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .headlineSmall)
        label.textColor = .textColorPrimary
        label.textAlignment = .center
        label.adjustsFontSizeToFitWidth = true
        label.text = context.texts.title
        return label
    }()

    lazy var descLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .bodyMedium)
        label.textColor = .textColorCardtext
        label.numberOfLines = 0
        label.textAlignment = .center
        label.text = context.texts.desc
        return label
    }()

    lazy var aliasView: ChatMyAliasInputView = {
        let avatarURL = AccountServiceInstance()?.userAccount?.metadata?.pictureURL
        let oldAlias: String?
        if let alias = context.currentAlias, alias.count > 0 {
            oldAlias = alias
        } else {
            oldAlias = AccountServiceInstance()?.userAccount?.metadata?.userName
        }
        let view = ChatMyAliasInputView(avatarURL: avatarURL, oldAlias: oldAlias)
        return view
    }()

    lazy var doneButton: CustomButton = {
        let button = CustomButton()
        button.backgroundColor = .brand7
        button.layer.cornerRadius = 4.0
        button.layer.masksToBounds = true
        button.titleFont = .pingFangSemibold(ofSize: .markLarge)
        button.titleColor = .white100
        button.titleText = "universal_done_button".localized
        button.addTarget(self, action: #selector(doneButtonAction), for: .touchUpInside)
        return button
    }()
}

extension ChatMyAliasViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorContainer
    }
}
