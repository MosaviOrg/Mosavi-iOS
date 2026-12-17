//
//  GroupChatEditInfoViewController.swift
//  MOSS
//

import MossClientUI
import MossClientNet
import MossClientDB
import Foundation
import NXNavigationExtension
import SnapKit
import SDWebImage
import CombineCocoa
import Combine
import MossKit

class GroupChatEditInfoViewController: BaseViewController {
    enum EnterFrom {
        case create
        case detailEditor
        case detailViewer
    }
    struct Configuration {
        let enterFrom: EnterFrom
        let selectedPubkeyList: [String]?
        let groupId: String?

        init(enterFrom: EnterFrom, selectedPubkeyList: [String]? = nil, groupId: String? = nil) {
            self.enterFrom = enterFrom
            self.selectedPubkeyList = selectedPubkeyList
            self.groupId = groupId
        }
    }

    let configuration: Configuration
    var viewModel: GroupChatEditInfoViewModel?
    init(configuration: Configuration) {
        self.configuration = configuration
        if let keyPair = AccountServiceInstance()?.keyPair {
            viewModel = .init(keyPair: keyPair)
            viewModel?.selectedPubkeyList = configuration.selectedPubkeyList
            viewModel?.groupId = configuration.groupId
        }
        super.init(nibName: nil, bundle: nil)
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .bgColorContainer
//        addKeyboardObserver()
        setupPageMode()
        updateGroupInfo()
    }

    private func setupPageMode() {
        guard configuration.enterFrom == .detailViewer else {
            return
        }
        nameView.nameTextField.isEnabled = false
        avatarIcon.isHidden = true
    }

    private func updateGroupInfo() {
        guard let groupId = viewModel?.groupId else {
            return
        }
        let groupEntity = GroupMetadataOpr.shared.find(id: groupId)
        viewModel?.groupEntity = groupEntity
        viewModel?.avatarImageURL = groupEntity?.avatarURL
        avatarButton.sd_setImage(with: groupEntity?.avatarURL, for: .normal, placeholderImage: .defaultGroupAvatar)
        avatarButton.sd_setImage(with: groupEntity?.avatarURL, for: .highlighted, placeholderImage: .defaultGroupAvatar)
        nameView.nameTextField.text = groupEntity?.name
        doneButton.backgroundColor = .brand7
    }

    // MARK: - Action

    @objc private func doneButtonAction() {
        nameView.nameTextField.resignFirstResponder()
        if let text = nameView.nameTextField.text, text.count > 0 {
            finishGroupEdit()
        }
    }

    @objc private func imageButtonAction() {
        nameView.nameTextField.resignFirstResponder()
        if configuration.enterFrom == .create {
            showAvatarSelectSheet()
        } else {
            showAvatarPreview()
        }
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

    private let avatarTopOffset = 12.0
    private let avatarWH = 80.0
    private let buttonHeight = 40.0
    private let buttonOffset = 24.0

    override func setupSubviews() {
        view.addSubview(contentView)
        contentView.addSubview(titleLabel)
        contentView.addSubview(avatarButton)
        avatarButton.addSubview(avatarIcon)
        contentView.addSubview(stackView)
        stackView.addArrangedSubview(nameView)
        if configuration.enterFrom == .create {
            stackView.addArrangedSubview(switchView)
        }
        view.addSubview(doneButton)
    }

    override func buildConstaints() {
        guard let nx_navigationBar else { return }
        contentView.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalTo(nx_navigationBar.snp.bottom).offset(60.0)
            make.bottom.equalTo(stackView)
        }
        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview()
            make.centerX.equalToSuperview()
        }
        avatarButton.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(avatarTopOffset)
            make.width.height.equalTo(avatarWH)
            make.centerX.equalToSuperview()
        }
        avatarIcon.snp.makeConstraints { make in
            make.width.height.equalTo(20.0)
            make.right.bottom.equalToSuperview()
        }
        stackView.snp.makeConstraints { make in
            make.horizontalEdges.equalToSuperview().inset(30)
            make.top.equalTo(avatarButton.snp.bottom).offset(24)
        }
        doneButton.snp.makeConstraints { make in
            make.horizontalEdges.equalToSuperview().inset(18)
            make.height.equalTo(buttonHeight)
            make.bottom.equalToSuperview().inset(SAFE_AREA_INSETS.bottom + buttonOffset)
        }
    }

    lazy var contentView: UIView = {
        return UIView()
    }()

    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .headlineSmall)
        label.textColor = .textColorPrimary
        if configuration.enterFrom == .create {
            label.text = "group_create_title".localized
        } else if configuration.enterFrom == .detailEditor {
            label.text = "group_edit_info_title".localized
        } else if configuration.enterFrom == .detailViewer {
            label.text = "group_detail_group_info".localized
        }
        return label
    }()

    lazy var avatarButton: CustomButton = {
        let button = CustomButton()
        button.image = .defaultGroupAvatar
        button.layer.cornerRadius = 4.0
        button.layer.masksToBounds = true
        button.addTarget(self, action: #selector(imageButtonAction), for: .touchUpInside)
        return button
    }()

    lazy var avatarIcon: UIImageView = {
        let imageView = UIImageView(image: .avatarCamera20)
        return imageView
    }()

    lazy var stackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.alignment = .fill
        stackView.distribution = .fill
        stackView.spacing = 0
        return stackView
    }()

    lazy var nameView: GroupChatEditNameView = {
        let view = GroupChatEditNameView()
        view.delegate = self
        return view
    }()

    lazy var switchView: GroupChatEditSwitchView = {
        let view = GroupChatEditSwitchView()
        view.delegate = self
        return view
    }()

    lazy var doneButton: CustomButton = {
        let button = CustomButton()
        button.backgroundColor = .brand3
        button.layer.cornerRadius = 4.0
        button.layer.masksToBounds = true
        button.titleFont = .pingFangSemibold(ofSize: .markLarge)
        button.titleColor = .white100
        if configuration.enterFrom == .create {
            button.titleText = "group_create_button".localized
        } else {
            button.titleText = "universal_done_button".localized
        }
        if configuration.enterFrom == .detailViewer {
            button.isHidden = true
        }
        button.addTarget(self, action: #selector(doneButtonAction), for: .touchUpInside)
        return button
    }()
}

extension GroupChatEditInfoViewController: GroupChatEditNameViewDelegate, GroupChatEditSwitchViewDelegate {
    func editSwitchDidChanged(isOn: Bool) {
        viewModel?.requireReview = isOn
    }

    func nameTextDidChanged(text: String?) {
        if let text, text.count > 0 {
            self.doneButton.backgroundColor = .brand7
        } else {
            self.doneButton.backgroundColor = .brand3
        }
    }
}

extension GroupChatEditInfoViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorContainer
    }
}
