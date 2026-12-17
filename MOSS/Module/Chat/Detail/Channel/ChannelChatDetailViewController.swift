//
//  ChannelChatDetailViewController.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import MossKit
import SnapKit

class ChannelChatDetailViewController: BaseViewController {

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    let channelId: String
    init(channelId: String) {
        self.channelId = channelId
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    var chatOperator: ChatOperator?
    var chatEntity: ChatEntity?
    var channelEntity: ChannelMetadataEntity?
    var selfMemberEntity: ChannelMemberEntity?

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = "channel_profile_info_entry_label".localized
        view.backgroundColor = .bgColorChatlistBackground
        if let keyPair = AccountServiceInstance()?.keyPair {
            chatOperator = ChatOperator(keyPair: keyPair)
        }
        setupBackView()
        reloadData()
        addObservers()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        headerBackView.width = tableView.width
    }

    // MARK: - Observer

    func addObservers() {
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
            selector: #selector(channelDidUpdate(_:)),
            name: .ChatDidUpserted,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(channelDidUpdate(_:)),
            name: .ChatMetadataDidUpserted,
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

    func reloadData() {
        chatEntity = ChatOpr.shared.find(id: channelId)
        channelEntity = ChannelMetadataOpr.shared.find(id: channelId)
        selfMemberEntity = ChannelMemberOpr.shared.findSelf(channelId: channelId)
        updateRightBarButtonItems()
        tableView.reloadData()
    }

    private func updateRightBarButtonItems() {
        var itemViews: [UIView] = []
        if selfMemberEntity != nil {
            itemViews.append(shareButton)
        }
        navigationItem.rightBarButtonItem = makeRightNavigationBarButtonItem(itemViews)
    }

    // MARK: - UI

    private let navigationButtonWH: CGFloat = 24.0
    override func setupSubviews() {
        view.addSubview(tableView)
    }

    override func buildConstaints() {
        guard let nx_navigationBar else { return }
        tableView.snp.makeConstraints { make in
            make.top.equalTo(nx_navigationBar.snp.bottom)
            make.left.bottom.right.equalToSuperview()
        }
    }

    var headerBackView = UIView()
    private func setupBackView() {
        headerBackView.backgroundColor = .bgColorContainer
        tableView.addSubview(headerBackView)
    }

    lazy var tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .plain)
        tableView.backgroundColor = .clear
        tableView.delegate = self
        tableView.dataSource = self
        tableView.separatorStyle = .none
        ChatDetailCellType.allCases.forEach { type in
            tableView.register(type.cellClass, forCellReuseIdentifier: type.cellIdentifier)
        }
        return tableView
    }()

    lazy var shareButton: CustomButton = {
        let button = CustomButton()
        button.image = UIImage(named: "channel_detail_share")
        button.addTarget(self, action: #selector(shareButtonAction), for: .touchUpInside)
        button.snp.makeConstraints { make in
            make.width.height.equalTo(navigationButtonWH).priority(.high)
        }
        return button
    }()
}

extension ChannelChatDetailViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorContainer
    }

    override var nx_shadowColor: UIColor? {
        return .bgColorSecondarycontainerActive
    }
}
