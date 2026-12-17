//
//  BaseChannelMemberSelectViewController.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

/// Base class for channel member selection pages (selection type)
/// Provides: search entry, grouped member list, basic multi-select flow
class BaseChannelMemberSelectViewController: BaseViewController {
    // MARK: - State

    let channelId: String
    let dataProvider: ChannelMemberListDataProvider

    /// Currently loaded members; does not represent all channel members.
    var loadedMembers: [ChannelMemberListModel] = []
    var displaySections: [ChannelMemberListSection] = []
    /// Current member filter type; subclasses that need to customize the first request parameters should set it before calling `super.viewDidLoad()`.
    var selectedFilterType: ChannelMemberFilterType = .all
    var selectedPubkeys: Set<String>

    // MARK: - Init

    init(
        channelId: String,
        dataProvider: ChannelMemberListDataProvider? = nil
    ) {
        self.channelId = channelId
        self.dataProvider = dataProvider ?? ChannelMemberRemoteDataProvider(channelId: channelId)
        self.selectedPubkeys = []
        super.init(nibName: nil, bundle: nil)
    }

    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = "channel_profile_manage_admin_select_members_list_title".localized
        view.backgroundColor = .bgColorPage
        navigationItem.leftBarButtonItem = .init(
            image: .closeBlack24,
            style: .plain,
            target: self,
            action: #selector(closeButtonAction)
        )
        memberListView.delegate = self
        memberListView.mode = .select(layoutStyle: .selectable)
        bottomView.delegate = self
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

    /// Overridable by subclasses: tap the search entry
    func enterSearchPage() {
        beginSearch()
    }

    /// Overridable by subclasses: search result list mode
    var searchMode: ChatMemberSearchView.Mode {
        return .channelMemberList
    }

    /// Overridable by subclasses: text shown when the member list is empty
    var emptyText: String {
        return "empty_list_no_selectable_members".localized
    }

    /// Overridable by subclasses: confirm selection
    func didConfirmSelection(selectedPubkeys: [String]) {}

    /// Overridable by subclasses: filter members before grouping (e.g. the remove-member page filters operable members by permission)
    func membersForDisplay(from members: [ChannelMemberListModel]) -> [ChannelMemberListModel] {
        return members
    }

    /// Overridable by subclasses: define member selectable state
    func selectionState(for member: ChannelMemberListModel) -> ChatMemberModel.State {
        if member.pubkey == AccountServiceInstance()?.loginPubkey {
            return .disable
        }
        return selectedPubkeys.contains(member.pubkey) ? .select : .unselect
    }

    /// Overridable by subclasses: define search result selectable state
    func searchModelState(pubkey: String) -> ChatMemberSearchState {
        if pubkey == AccountServiceInstance()?.loginPubkey {
            return .disable
        }
        return selectedPubkeys.contains(pubkey) ? .select : .unselect
    }

    /// Business validation before selecting a candidate member; returning false keeps it unselected.
    func shouldSelectMember(pubkey: String) -> Bool {
        return true
    }

    // MARK: - UI

    override func setupSubviews() {
        view.addSubview(searchEntryView)
        view.addSubview(memberListView)
        view.addSubview(bottomBackView)
        view.addSubview(bottomView)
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
            make.top.equalTo(searchEntryView.snp.bottom)
            make.left.right.equalToSuperview()
            make.bottom.equalTo(bottomBackView.snp.top)
        }
        bottomBackView.snp.makeConstraints { make in
            make.left.right.bottom.equalToSuperview()
            make.height.equalTo(ChatSelectBottomView.height + SAFE_AREA_INSETS.bottom)
        }
        bottomView.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.bottom.equalToSuperview().inset(SAFE_AREA_INSETS.bottom)
            make.height.equalTo(ChatSelectBottomView.height)
        }
        searchBar.snp.makeConstraints { make in
            make.top.equalTo(nx_navigationBar.snp.bottom)
            make.left.right.equalToSuperview()
            make.height.equalTo(ChatBaseUI.Member.SearchCellHeight)
        }
        searchView.snp.makeConstraints { make in
            make.top.equalTo(searchBar.snp.bottom)
            make.left.right.equalToSuperview()
            make.bottom.equalTo(bottomBackView.snp.top)
        }
    }

    private(set) lazy var searchEntryView: ChannelMemberSearchEntryView = {
        let view = ChannelMemberSearchEntryView()
        view.tapAction = { [weak self] in
            self?.enterSearchPage()
        }
        return view
    }()

    private(set) lazy var memberListView: ChannelMemberListView = {
        let view = ChannelMemberListView()
        return view
    }()

    private(set) lazy var bottomBackView: UIView = {
        let view = UIView()
        view.backgroundColor = .bgColorSecondarycontainer
        return view
    }()

    private(set) lazy var bottomView: ChatSelectBottomView = {
        let view = ChatSelectBottomView()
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

extension BaseChannelMemberSelectViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorPage
    }
}
