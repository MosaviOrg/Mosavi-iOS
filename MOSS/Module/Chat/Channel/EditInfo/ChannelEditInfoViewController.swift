//
//  ChannelEditInfoViewController.swift
//  MOSS
//

import MossClientUI
import UIKit
import MossKit
import SnapKit

final class ChannelEditInfoViewController: BaseViewController {

    enum EnterFrom {
        case create
        case detailEditor
        case detailViewer
    }

    struct Configuration {
        let enterFrom: EnterFrom
        let channelId: String?

        init(
            enterFrom: EnterFrom,
            channelId: String? = nil
        ) {
            self.enterFrom = enterFrom
            self.channelId = channelId
        }
    }

    let configuration: Configuration
    let viewModel: ChannelEditInfoViewModel?

    init(configuration: Configuration) {
        self.configuration = configuration
        if let keyPair = AccountServiceInstance()?.keyPair {
            let vm = ChannelEditInfoViewModel(keyPair: keyPair)
            vm.channelId = configuration.channelId
            viewModel = vm
        } else {
            viewModel = nil
        }
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .bgColorContainer
        setupPageMode()
        setupKeyboardDismissGesture()
        viewModel?.prepareForEditIfNeeded()
        applyDraftIfNeeded()
        refreshFormState()
    }

    override func setupSubviews() {
        view.addSubview(titleLabel)
        view.addSubview(avatarImageView)
        avatarImageView.addSubview(cameraBadgeImageView)
        view.addSubview(formView)
        view.addSubview(createButton)
    }

    override func buildConstaints() {
        titleLabel.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            if let nx_navigationBar {
                make.top.equalTo(nx_navigationBar.snp.bottom).offset(60)
            } else {
                make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(60)
            }
        }

        avatarImageView.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(12)
            make.centerX.equalToSuperview()
            make.width.height.equalTo(80)
        }
        cameraBadgeImageView.snp.makeConstraints { make in
            make.width.height.equalTo(16)
            make.right.bottom.equalToSuperview().inset(2)
        }

        formView.snp.makeConstraints { make in
            make.top.equalTo(avatarImageView.snp.bottom).offset(24)
            make.centerX.equalToSuperview()
            make.left.equalToSuperview().offset(30)
            make.right.equalToSuperview().offset(-30)
        }

        createButton.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(16)
            make.right.equalToSuperview().inset(16)
            make.height.equalTo(40)
            make.bottom.equalTo(view.safeAreaLayoutGuide.snp.bottom).inset(24)
            make.top.greaterThanOrEqualTo(formView.snp.bottom).offset(24)
        }
    }

    func channelNameValue() -> String {
        return formView.channelName
    }

    func channelIntroductionValue() -> String {
        return formView.channelIntroduction
    }

    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .headlineSmall)
        label.textColor = .textColorPrimary
        label.text = "channel_create_channel_page_title".localized
        return label
    }()

    lazy var avatarImageView: AvatarView = {
        let view = AvatarView()
        view.channelAvatarURL = nil
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(channelAvatarButtonAction))
        view.addGestureRecognizer(tapGesture)
        return view
    }()

    lazy var cameraBadgeImageView: UIImageView = {
        let imageView = UIImageView(image: .avatarCamera20)
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()

    lazy var formView: ChannelEditFormView = {
        let view = ChannelEditFormView()
        view.onInputChanged = { [weak self] in
            self?.updateDraftFromInputs()
            self?.refreshCreateButtonState()
        }
        return view
    }()

    lazy var createButton: VariantButton = {
        let button = VariantButton(.primary)
        button.setTitle("group_create_button".localized, for: .normal)
        button.isEnabled = false
        button.addTarget(self, action: #selector(channelCreateButtonAction), for: .touchUpInside)
        return button
    }()

    private func setupKeyboardDismissGesture() {
        view.enableTapToDismissKeyboard(excluding: [formView])
    }
}

extension ChannelEditInfoViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorContainer
    }
}
