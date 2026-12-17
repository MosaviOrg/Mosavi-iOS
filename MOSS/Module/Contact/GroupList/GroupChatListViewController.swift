//
//  GroupChatListViewController.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import MossKit
import SnapKit

class GroupChatListViewController: BaseViewController {

    let config: PresentGroupListConfiguration
    init(config: PresentGroupListConfiguration) {
        self.config = config
        super.init(nibName: nil, bundle: nil)
    }

    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .bgColorPage
        navigationItem.title = "contacts_group_chats_title".localized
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

    // MARK: - Observers

    private func addObservers() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(groupNotificationDidChanged),
            name: .groupNotificationDidChanged,
            object: nil
        )
    }

    @objc private func groupNotificationDidChanged() {
        DispatchQueue.asyncMain { [weak self] in
            self?.updateNotificationBadge()
        }
    }

    // MARK: - Data

    var groupEntities: [GroupMetadataEntity] = []
    func reloadData() {
        buildData()
        tableView.reloadData()
        if groupEntities.isEmpty {
            view.addEmptyView(emptyImage: .defaultData, emptyText: "empty_list_contact_saved_group".localized)
            tableView.isScrollEnabled = false
        } else {
            view.removeEmptyView()
            tableView.isScrollEnabled = true
        }
    }

    private func buildData() {
        var groupEntities: [GroupMetadataEntity] = []
        switch config.enterFrom {
        case .contactTab:
            groupEntities = GroupMetadataOpr.shared.listSavedToContacts()
        case .forward:
            groupEntities = GroupMetadataOpr.shared.listSavedToContacts()
            groupEntities = groupEntities.filter { entity in
                // Filter out groups the current user is not in
                return GroupMemberOpr.shared.findSelf(groupId: entity.id) != nil
            }
        }
        groupEntities.forEach { entity in
            if config.prepareGroupSelect?(entity.id) == true {
                entity.multiSelectState = .select
            }
            if let count = GroupMemberOpr.shared.countMembers(for: entity.id) {
                entity.memberCount = count
            }
        }
        self.groupEntities = groupEntities
    }

    // MARK: - UI

    private func setupNotificationButton() {
        guard config.enterFrom == .contactTab else { return }
        navigationItem.rightBarButtonItem = UIBarButtonItem(customView: notificationButton)
        updateNotificationBadge()
    }

    func updateNotificationBadge() {
        let hasBadge = (ChatServiceInstance()?.groupNotificationBadgeCount ?? 0) > 0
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
        guard let nx_navigationBar else {
            return
        }
        tableView.snp.makeConstraints { make in
            make.top.equalTo(nx_navigationBar.snp.bottom)
            make.left.right.equalToSuperview()
            make.bottom.equalToSuperview().inset(tableViewBottomInset)
        }
        searchBar.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalTo(nx_navigationBar.snp.bottom)
            make.height.equalTo(GroupChatListBaseUI.SearchCellHeight)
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
        GroupChatListCellType.allCases.forEach { type in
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
            searchType = .contactGroup
            viewType = .normal
        case .forward:
            searchType = .forwardGroup
            viewType = .multiSelect
        }
        let config = SearchResultViewConfiguration(
            searchType: searchType,
            viewType: viewType,
            cancelSearchBlock: { [weak self] in
                self?.endSearch()
            },
            prepareUserSelect: { [weak self] groupId in
                guard let self else { return false }
                return self.config.prepareGroupSelect?(groupId) ?? false
            },
            checkContactSelect: { [weak self] groupId in
                guard let self else { return true }
                return self.config.checkGroupSelect?(groupId) ?? true
            },
            completeContactSelect: { [weak self] groupId in
                self?.didSelectSearchGroup(groupId: groupId)
            })
        let resultView = SearchServiceInstance()?.buildSearchResultView(config: config)
        resultView?.isHidden = true
        return resultView
    }()
}

extension GroupChatListViewController {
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
