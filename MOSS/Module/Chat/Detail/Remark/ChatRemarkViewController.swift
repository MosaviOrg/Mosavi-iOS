//
//  ChatRemarkViewController.swift
//  MOSS
//

import MossClientUI
import UIKit
import SnapKit
import YYText
import MossKit

class ChatRemarkViewController: BaseViewController {
    let context: ChatRemarkContext
    init(context: ChatRemarkContext) {
        self.context = context
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .bgColorContainer
        updateUI()
        addKeyboardObserver()
        remarkView.textField.becomeFirstResponder()
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        updateUI()
    }

    private func updateUI() {
        let actionString = useNameActionText
        let fullString = context.displayName + " " + actionString
        let attributedString = NSMutableAttributedString(string: fullString)
        attributedString.yy_font = .pingFangRegular(ofSize: .bodySmall)
        attributedString.yy_color = .textColorPrimary.resolvedAppearanceColor
        attributedString.yy_alignment = .left
        let actionRange = (fullString as NSString).range(of: actionString)
        attributedString.yy_setTextHighlight(actionRange, color: .friend3, backgroundColor: .clear) { [weak self] _, _, _, _ in
            self?.useDisplayNameAction()
        }
        tipRightLabel.attributedText = attributedString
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
    private let titleText = "group_remark_title".localized
    private let placeholderText = "group_remark_title".localized
    private let useNameActionText = "group_edit_info_group_input".localized

    override func setupSubviews() {
        view.addSubview(titleLabel)
        view.addSubview(descLabel)
        view.addSubview(remarkView)
        view.addSubview(doneButton)
        view.addSubview(tipLeftLabel)
        view.addSubview(tipRightLabel)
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
        remarkView.snp.makeConstraints { make in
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
        tipLeftLabel.snp.makeConstraints { make in
            make.top.equalTo(remarkView.snp.bottom).offset(12.0)
            make.left.equalTo(remarkView).offset(5.0)
        }
        tipRightLabel.snp.makeConstraints { make in
            make.top.equalTo(tipLeftLabel)
            make.left.equalTo(tipLeftLabel.snp.right).offset(8.0)
            make.right.equalTo(remarkView).inset(5.0)
        }
    }

    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .headlineSmall)
        label.textColor = .textColorPrimary
        label.textAlignment = .center
        label.text = titleText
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

    lazy var remarkView: ChatRemarkInputView = {
        return ChatRemarkInputView(
            config: .init(
                avatarURL: context.avatarURL,
                avatarPlaceholder: context.avatarPlaceholder,
                text: context.currentRemark,
                placeholder: placeholderText,
                maxLength: context.maxLength
            )
        )
    }()

    lazy var tipLeftLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .bodySmall)
        label.textColor = .textColorPrimary
        label.text = context.texts.namePrefix
        return label
    }()

    lazy var tipRightLabel: YYLabel = {
        let label = YYLabel()
        label.font = .pingFangRegular(ofSize: .bodySmall)
        label.textColor = .textColorPrimary
        label.numberOfLines = 0
        label.textAlignment = .left
        label.isUserInteractionEnabled = true
        return label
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

extension ChatRemarkViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorContainer
    }
}
