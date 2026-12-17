//
//  ChatMemberSearchView.swift
//  MOSS
//

import MossClientUI
import Foundation
import SnapKit
import MossKit
import MJRefresh

class ChatMemberSearchView: BaseView {

    weak var delegate: ChatMemberSearchViewDelegate?

    let config: Configuration
    let manager = SearchManager()
    init(config: Configuration) {
        self.config = config
        super.init(frame: .zero)
        reloadData()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public func changeModelState(pubkey: String, isSelected: Bool) {
        for model in searchModels where model.chatID == pubkey {
            model.multiSelectState = isSelected ? .select : .unselect
            break
        }
        reloadData()
    }

    // MARK: - Search

    var searchText: String?
    var searchModels: [SearchUserModel] = []
    let searchThrottler = Throttler(
        interval: 1.0,
        options: ThrottleOptions(leading: true, trailing: true)
    )
    let loadMoreSearchGate = RateLimitGate(interval: 0.7)
    /// Current remote search page; 1 for the first search, updated from the API response after the footer loads successfully.
    var remoteSearchPage = 1

    func reloadData() {
        if isEmptyString(searchText) {
            initView.isHidden = false
            tableView.isHidden = true
        } else {
            initView.isHidden = true
            tableView.isHidden = false
        }
        tableView.reloadData()
    }

    // MARK: - UI

    override func setupSubviews() {
        addSubview(initView)
        addSubview(tableView)
    }

    override func buildConstraints() {
        initView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        tableView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    lazy var initView: UIView = {
        let view = UIView()
        if config.mode == .groupMemberList || config.mode == .channelMemberList {
            view.backgroundColor = .black26
        } else {
            view.backgroundColor = .bgColorPage
        }
        let tap = UITapGestureRecognizer.gestureRecognizer { [weak self] _ in
            self?.delegate?.searchDidCanceled()
        }
        view.addGestureRecognizer(tap)
        return view
    }()

    lazy var tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .plain)
        tableView.backgroundColor = .bgColorPage
        tableView.delegate = self
        tableView.dataSource = self
        tableView.separatorStyle = .none
        tableView.sectionHeaderHeight = 0.0
        tableView.isHidden = true
        tableView.keyboardDismissMode = .onDrag
        ChatMemberListCellType.allCases.forEach { type in
            tableView.register(type.cellClass, forCellReuseIdentifier: type.cellIdentifier)
        }
        return tableView
    }()

    lazy var loadFooter: MJRefreshAutoNormalFooter = {
        let footer = MJRefreshAutoNormalFooter(
            refreshingTarget: self,
            refreshingAction: #selector(beginFooterLoadMore)
        )
        footer.setTitle("", for: .idle)
        footer.setTitle("", for: .refreshing)
        footer.setTitle("", for: .noMoreData)
        footer.stateLabel?.isHidden = true
        footer.labelLeftInset = 0
        return footer
    }()

    @objc private func beginFooterLoadMore() {
        loadMoreSearchModelsIfNeeded()
    }
}
