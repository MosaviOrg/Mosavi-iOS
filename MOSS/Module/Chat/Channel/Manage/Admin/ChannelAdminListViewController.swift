//
//  ChannelAdminListViewController.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

final class ChannelAdminListViewController: BaseViewController {
    let channelId: String
    let viewModel: ChannelAdminListViewModel

    init(channelId: String) {
        self.channelId = channelId
        self.viewModel = ChannelAdminListViewModel(channelId: channelId)
        super.init(nibName: nil, bundle: nil)
    }

    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .bgColorPage
        addObservers()
    }

    // MARK: - Observer

    private func addObservers() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(channelDidUpdate(_:)),
            name: .ChannelMetadataEntityDidUpserted,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(channelDidUpdate(_:)),
            name: .ChannelMemberDidUpserted,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(userMetadataDidUpdate(_:)),
            name: .UserMetadataEntityDidUpserted,
            object: nil
        )
    }

    @objc
    private func channelDidUpdate(_ notification: Notification) {
        guard let id = notification.object as? String, id == channelId else {
            return
        }
        DispatchQueue.asyncMain { [weak self] in
            self?.reloadData()
        }
    }

    @objc
    private func userMetadataDidUpdate(_ notification: Notification) {
        guard let pubkey = notification.object as? String,
              viewModel.adminPubkeys.contains(pubkey) else {
            return
        }
        DispatchQueue.asyncMain { [weak self] in
            self?.reloadData()
        }
    }

    func reloadData() {
        viewModel.updateAdminList()
        memberView.reloadData()
    }

    // MARK: - UI

    override func setupSubviews() {
        view.addSubview(contentStack)
        view.addSubview(memberView)
        let maxAdminCount = "\(AppSettings.Chat.channelAdminMaxCount)"
        let bulletText = "channel_profile_manage_admin_permissions_and_limit_tips".localizedFormat("\(maxAdminCount)")
        bulletLabel.setBulletText(bulletText)
        contentStack.addArrangedSubview(titleLabel)
        contentStack.setCustomSpacing(20, after: titleLabel)
        contentStack.addArrangedSubview(bulletLabel)

        memberView.delegate = self
        memberView.reloadData()
    }

    override func buildConstaints() {
        contentStack.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(12)
            make.left.right.equalToSuperview().inset(36)
        }
        memberView.snp.makeConstraints { make in
            make.top.equalTo(contentStack.snp.bottom).offset(40)
            make.left.right.equalToSuperview().inset(36)
            make.bottom.equalTo(view.safeAreaLayoutGuide.snp.bottom)
        }
    }

    private lazy var contentStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.alignment = .fill
        stack.distribution = .fill
        stack.spacing = 0
        return stack
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "channel_profile_manage_admin_menu".localized
        label.font = .pingFangSemibold(ofSize: .titleLarge)
        label.textColor = .textColorPrimary
        label.textAlignment = .center
        return label
    }()

    private let bulletLabel: BulletLabel = {
        let label = BulletLabel()
        return label
    }()

    private lazy var memberView: ChatAdminListMemberView = {
        let view = ChatAdminListMemberView(dataSource: viewModel)
        return view
    }()
}

extension ChannelAdminListViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorPage
    }
}
