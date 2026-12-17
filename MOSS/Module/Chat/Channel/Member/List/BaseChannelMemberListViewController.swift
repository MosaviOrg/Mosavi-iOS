//
//  BaseChannelMemberListViewController.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

/// Base class for channel member list pages (management type)
/// Provides: navigation area, search area, grouped member list
class BaseChannelMemberListViewController: BaseViewController {
    let channelId: String
    let dataProvider: ChannelMemberListDataProvider
    init(channelId: String, dataProvider: ChannelMemberListDataProvider? = nil) {
        self.channelId = channelId
        self.dataProvider = dataProvider ?? ChannelMemberRemoteDataProvider(channelId: channelId)
        super.init(nibName: nil, bundle: nil)
    }

    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        reloadTasksByFilter.values.forEach { $0.cancel() }
        NotificationCenter.default.removeObserver(self)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = "channel_profile_member_avatars_label".localized
        view.backgroundColor = .bgColorPage
        reloadData()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if searchBar.isHidden == false {
            navigationController?.navigationBar.isHidden = true
            nx_navigationBar?.isHidden = true
        }
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.navigationBar.isHidden = false
        nx_navigationBar?.isHidden = false
    }

    // MARK: - Public API

    /// Overridable by subclasses: tap a member row
    func didSelectMember(pubkey: String) {}

    /// Overridable by subclasses: tap @all
    func didSelectMentionAll() {}

    /// Overridable by subclasses: search result list mode
    var searchMode: ChatMemberSearchView.Mode {
        return .channelMemberList
    }

    /// Overridable by subclasses: search result selected state
    func searchModelState(pubkey: String) -> ChatMemberSearchState {
        return .unselect
    }

    /// Overridable by subclasses: secondary filtering of the member list before grouping (e.g. hide self)
    func membersForDisplay(from members: [ChannelMemberListModel]) -> [ChannelMemberListModel] {
        return members
    }

    /// Overridable by subclasses: rebuild the display groups
    func rebuildSections() {
        rebuildSectionsImpl()
    }

    /// Overridable by subclasses: reload the current member list data.
    func reloadData() {
        let requestFilterType = selectedFilterType
        reloadMemberPageIfNeeded(
            filterType: requestFilterType,
            applyPage: { [weak self] page, filterType in
                self?.applyLoadedPage(page, filterType: filterType)
            },
            endFooter: { [weak self] filterType in
                self?.endFooterLoadMoreIfNeeded(filterType: filterType)
            }
        )
    }

    /// Overridable by subclasses: load the next page of the current member list.
    func loadMoreIfNeeded() {
        let filterType = selectedFilterType
        loadMoreMemberPageIfNeeded(
            filterType: filterType,
            applyPage: { [weak self] page, filterType in
                self?.applyLoadedPage(page, filterType: filterType, appending: true)
            },
            endFooter: { [weak self] filterType in
                self?.endFooterLoadMoreIfNeeded(filterType: filterType)
            }
        )
    }

    // MARK: - Data

    /// Members loaded under the current filter; does not represent all channel members.
    var loadedMembers: [ChannelMemberListModel] = []
    /// UI display data grouped by role.
    var displaySections: [ChannelMemberListSection] = []
    /// Current member filter type; subclasses that need to customize the first request parameters should set it before calling `super.viewDidLoad()`.
    var selectedFilterType: ChannelMemberFilterType = .all
    var reloadTasksByFilter: [ChannelMemberFilterType: Task<Void, Never>] = [:]

    // MARK: - UI

    var memberListTopAnchorView: UIView {
        return searchEntryView
    }

    var memberListBottomAnchorItem: ConstraintItem {
        return view.snp.bottom
    }

    override func setupSubviews() {
        view.addSubview(searchEntryView)
        view.addSubview(memberListView)
        view.addSubview(searchView)
        view.addSubview(searchBar)
    }

    override func buildConstaints() {
        guard let nx_navigationBar else { return }
        searchEntryView.snp.makeConstraints { make in
            make.top.equalTo(nx_navigationBar.snp.bottom)
            make.left.right.equalToSuperview()
            make.height.equalTo(ChatBaseUI.Member.SearchCellHeight)
        }
        memberListView.snp.makeConstraints { make in
            make.top.equalTo(memberListTopAnchorView.snp.bottom)
            make.left.right.equalToSuperview()
            make.bottom.equalTo(memberListBottomAnchorItem)
        }
        searchBar.snp.makeConstraints { make in
            make.top.equalTo(nx_navigationBar.snp.bottom)
            make.left.right.equalToSuperview()
            make.height.equalTo(ChatBaseUI.Member.SearchCellHeight)
        }
        searchView.snp.makeConstraints { make in
            make.top.equalTo(searchBar.snp.bottom)
            make.left.right.bottom.equalToSuperview()
        }
    }

    func remakeMemberListConstraints() {
        memberListView.snp.remakeConstraints { make in
            make.top.equalTo(memberListTopAnchorView.snp.bottom)
            make.left.right.equalToSuperview()
            make.bottom.equalTo(memberListBottomAnchorItem)
        }
    }

    private(set) lazy var searchEntryView: ChannelMemberSearchEntryView = {
        let view = ChannelMemberSearchEntryView()
        view.tapAction = { [weak self] in
            self?.beginSearch()
        }
        return view
    }()

    private(set) lazy var memberListView: ChannelMemberListView = {
        let view = ChannelMemberListView()
        view.mode = .browse
        view.delegate = self
        return view
    }()

    private(set) lazy var searchBar: MossSearchBar = {
        let bar = MossSearchBar()
        bar.isHidden = true
        bar.alpha = 0.0
        bar.delegate = self
        return bar
    }()

    private(set) lazy var searchView: ChatMemberSearchView = {
        let config = ChatMemberSearchView.Configuration(mode: searchMode, chatId: channelId)
        let view = ChatMemberSearchView(config: config)
        view.delegate = self
        view.isHidden = true
        return view
    }()
}

extension BaseChannelMemberListViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorPage
    }
}
