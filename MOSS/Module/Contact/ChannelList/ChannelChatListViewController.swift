//
//  ChannelChatListViewController.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import MossKit
import NXNavigationExtension
import SnapKit

class ChannelChatListViewController: BaseViewController {

    let config: PresentChannelListConfiguration
    init(config: PresentChannelListConfiguration) {
        self.config = config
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
        navigationItem.title = "channel_terms_channel_titlecase".localized
        setupNotificationButton()
        addObservers()
        reloadData()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.navigationBar.isHidden = false
        nx_navigationBar?.isHidden = false
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if searchBar.isHidden == false {
            navigationController?.navigationBar.isHidden = true
            nx_navigationBar?.isHidden = true
        }
        reloadData()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        searchBackView.width = tableView.width
    }

    // MARK: - Observer

    private func addObservers() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(channelDidUpdated(_:)),
            name: .ChannelMetadataEntityDidUpserted,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(channelNotificationDidChanged(_:)),
            name: .channelNotificationDidChanged,
            object: nil
        )
    }

    @objc private func channelDidUpdated(_ notification: Notification) {
        DispatchQueue.asyncMain { [weak self] in
            self?.reloadData()
        }
    }

    @objc private func channelNotificationDidChanged(_ notification: Notification) {
        DispatchQueue.asyncMain { [weak self] in
            self?.updateNotificationBadge()
        }
    }

    // MARK: - Data

    var channelEntities: [ChannelMetadataEntity] = []

    func reloadData() {
        buildData()
        tableView.reloadData()

        if channelEntities.isEmpty {
            view.addEmptyView(emptyImage: .defaultData, emptyText: "empty_list_contact_saved_channel".localized)
            tableView.isScrollEnabled = false
        } else {
            view.removeEmptyView()
            tableView.isScrollEnabled = true
        }
    }

    private func buildData() {
        switch config.enterFrom {
        case .contactTab:
            channelEntities = ChannelMetadataOpr.shared.listSavedToContacts()
        case .forward:
            channelEntities = ChannelMetadataOpr.shared.listSavedToContacts()
            channelEntities = channelEntities.filter { entity in
                // Filter out channels the current user is not in
                return ChannelMemberOpr.shared.findSelf(channelId: entity.id) != nil
            }
        }
        channelEntities.forEach { entity in
            if config.enterFrom == .forward, entity.multiSelectDisableReason != nil {
                entity.multiSelectState = .disable
            } else if config.prepareChannelSelect?(entity.id) == true {
                entity.multiSelectState = .select
            } else {
                entity.multiSelectState = .unselect
            }
        }
    }

    // MARK: - UI

    private func setupNotificationButton() {
        guard config.enterFrom == .contactTab else { return }
        navigationItem.rightBarButtonItem = UIBarButtonItem(customView: notificationButton)
        updateNotificationBadge()
    }

    func updateNotificationBadge() {
        let hasBadge = (ChatServiceInstance()?.channelNotificationBadgeCount ?? 0) > 0
        notificationButton.badgeView.isHidden = !hasBadge
    }

    lazy var notificationButton: GroupChatListNotificationButton = {
        let button = GroupChatListNotificationButton()
        button.addTarget(self, action: #selector(notificationButtonAction), for: .touchUpInside)
        return button
    }()

    var tableViewBottomInset: CGFloat {
        switch config.enterFrom {
        case .contactTab:
            return 0
        case .forward:
            return 54.0 + SAFE_AREA_INSETS.bottom
        }
    }

    var hideNavigationBar: Bool = false

    override func setupSubviews() {
        view.addSubview(tableView)
        view.addSubview(searchBar)
        if let resultView {
            view.addSubview(resultView)
        }
        setupBackView()
    }

    override func buildConstaints() {
        guard let nx_navigationBar else { return }
        tableView.snp.makeConstraints { make in
            make.top.equalTo(nx_navigationBar.snp.bottom)
            make.left.right.equalToSuperview()
            make.bottom.equalToSuperview().inset(tableViewBottomInset)
        }
        searchBar.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalTo(nx_navigationBar.snp.bottom)
            make.height.equalTo(ChannelChatListBaseUI.SearchCellHeight)
        }
        resultView?.snp.makeConstraints { make in
            make.top.equalTo(searchBar.snp.bottom)
            make.left.right.bottom.equalTo(tableView)
        }
    }

    var searchBackView = UIView()
    private func setupBackView() {
        searchBackView.backgroundColor = .bgColorPage
        tableView.addSubview(searchBackView)
    }

    lazy var tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .plain)
        tableView.backgroundColor = .bgColorContainer
        tableView.delegate = self
        tableView.dataSource = self
        tableView.separatorStyle = .none
        tableView.contentInsetAdjustmentBehavior = .never
        ChannelChatListCellType.allCases.forEach { type in
            tableView.register(type.cellClass, forCellReuseIdentifier: type.cellIdentifier)
        }
        return tableView
    }()

    lazy var searchBar: MossSearchBar = {
        let bar = MossSearchBar()
        bar.isHidden = true
        bar.alpha = 0.0
        bar.delegate = self
        return bar
    }()

    lazy var resultView: SearchResultView? = {
        let searchType: SearchResultViewConfiguration.SearchType
        let viewType: SearchResultViewConfiguration.ViewType
        switch config.enterFrom {
        case .contactTab:
            searchType = .contactChannel
            viewType = .normal
        case .forward:
            searchType = .forwardChannel
            viewType = .multiSelect
        }
        let config = SearchResultViewConfiguration(
            searchType: searchType,
            viewType: viewType,
            cancelSearchBlock: { [weak self] in
                self?.endSearch()
            },
            prepareUserSelect: { [weak self] channelId in
                guard let self else { return false }
                return self.config.prepareChannelSelect?(channelId) ?? false
            },
            checkContactSelect: { [weak self] channelId in
                guard let self else { return true }
                return self.config.checkChannelSelect?(channelId) ?? true
            },
            completeContactSelect: { [weak self] channelId in
                self?.didSelectSearchChannel(channelId: channelId)
            })
        let resultView = SearchServiceInstance()?.buildSearchResultView(config: config)
        resultView?.isHidden = true
        return resultView
    }()
}

extension ChannelChatListViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorPage
    }

    override var nx_useSystemBackButton: Bool {
        return hideNavigationBar
    }

    override var nx_translucentNavigationBar: Bool {
        return hideNavigationBar
    }
}
