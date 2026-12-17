//
//  SearchMoreViewController.swift
//  MOSS
//

import MossClientUI
import Foundation
import SnapKit
import MJRefresh
import MossKit

protocol SearchMoreViewControllerDelegate: AnyObject {
    func searchMore(_ viewController: SearchMoreViewController, isModelSelected model: SearchBaseModel) -> Bool
    func searchMore(_ viewController: SearchMoreViewController, modeleSelectable model: SearchBaseModel) -> Bool
    func searchMore(_ viewController: SearchMoreViewController, didSelectModel model: SearchBaseModel)
}

class SearchMoreViewController: BaseViewController {
    enum SearchMoreType {
        case contact
        case group
        case channelJoined
        case channelUnjoined
        case chat
    }

    enum EnterFrom {
        case search
        case forward
    }

    struct Configuration {
        let searchType: SearchMoreType
        let enterFrom: EnterFrom
        let initSearchText: String?
        let initModels: [SearchBaseModel]
    }

    weak var delegate: SearchMoreViewControllerDelegate?

    let config: Configuration
    let manager = SearchManager()
    init(config: Configuration) {
        self.config = config
        searchText = config.initSearchText
        models = config.initModels
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .bgColorPage
        reloadData()
        enableLoadMore(enable: models.count >= searchLimit)
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        searchBar.searchTextField.resignFirstResponder()
    }

    // MARK: - Search

    let searchLimit = 20
    var searchText: String?
    var isLoading: Bool = false
    var models: [SearchBaseModel] = []
    var data: [SearchResultCellType] = []
    var currentPage: Int = 1
    private let searchThrottler = Throttler(
        interval: 0.8,
        options: ThrottleOptions(leading: true, trailing: true)
    )
    var remoteSearchTask: Task<Void, Never>?

    func beginSearch() {
        guard let searchText else {
            return
        }
        switch config.searchType {
        case .contact:
            manager.searchContact(text: searchText, completion: { [weak self] contacts in
                guard let self else { return }
                self.models = prepareHandleData(models: contacts)
                reloadData()
            })
        case .group:
            switch config.enterFrom {
            case .search:
                manager.searchGroup(text: searchText, completion: { [weak self] groups in
                    guard let self else { return }
                    self.models = prepareHandleData(models: groups)
                    reloadData()
                })
            case .forward:
                manager.searchJoiningGroup(text: searchText) { [weak self] groups in
                    guard let self else { return }
                    self.models = prepareHandleData(models: groups)
                    reloadData()
                }
            }
        case .channelJoined:
            manager.searchJoiningChannel(text: searchText) { [weak self] channels in
                guard let self else { return }
                self.models = prepareHandleData(models: channels)
                reloadData()
            }
        case .channelUnjoined:
            searchThrottler.throttle { [weak self] in
                self?.requestUnjoinedChannels(isLoadMore: false)
            }
        case .chat:
            requestChatMessages(isLoadMore: false)
        }
    }

    func clearSearch() {
        searchThrottler.cancel()
        remoteSearchTask?.cancel()
        remoteSearchTask = nil
        isLoading = false
        currentPage = 1
        searchText = nil
        models.removeAll()
        reloadData()
        enableLoadMore(enable: false)
    }

    // MARK: - Subview

    override func setupSubviews() {
        view.addSubview(searchBar)
        view.addSubview(tableView)
    }

    override func buildConstaints() {
        searchBar.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.height.equalTo(SearchBaseUI.Bar.height + SAFE_AREA_INSETS.top)
            make.top.equalToSuperview()
        }
        var tableViewBottomInset = 0.0
        if config.enterFrom == .forward {
            tableViewBottomInset = 54.0 + SAFE_AREA_INSETS.bottom
        }
        tableView.snp.makeConstraints { make in
            make.top.equalTo(searchBar.snp.bottom)
            make.left.right.equalToSuperview()
            make.bottom.equalToSuperview().inset(tableViewBottomInset)
        }
    }

    lazy var searchBar: SearchBar = {
        let config = SearchBarConfiguration(initSearchText: config.initSearchText, showBackButton: true)
        let bar = SearchBar(config: config)
        bar.searchDidBackBlock = { [weak self] in
            guard let self else { return }
            navigationController?.popViewController(animated: true)
        }
        bar.searchDidCancelBlock = { [weak self] in
            guard let self else { return }
            navigationController?.popToRootViewController(animated: true)
        }
        bar.textDidChangedBlock = { [weak self] text in
            guard let self else { return }
            searchText = text
            if isEmptyString(text) {
                clearSearch()
            } else {
                beginSearch()
            }
        }
        bar.searchDidReturnBlock = { [weak self] text in
            guard let self else { return }
            searchText = text
            beginSearch()
        }
        bar.searchDidClearBlock = { [weak self] in
            guard let self else { return }
            clearSearch()
        }
        return bar
    }()

    lazy var tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .plain)
        tableView.backgroundColor = .clear
        tableView.delegate = self
        tableView.dataSource = self
        tableView.separatorStyle = .none
        tableView.sectionHeaderHeight = 0.0
        tableView.keyboardDismissMode = .onDrag
        SearchResultCellType.allCases.forEach { type in
            tableView.register(type.cellClass, forCellReuseIdentifier: type.cellIdentifier)
        }
        return tableView
    }()

    lazy var refreshFooter: MJRefreshAutoNormalFooter = {
        let footer = MJRefreshAutoNormalFooter(refreshingTarget: self, refreshingAction: #selector(beginFooterLoadMore))
        footer.setTitle("", for: .idle)
        footer.setTitle("", for: .refreshing)
        footer.setTitle("", for: .noMoreData)
        footer.labelLeftInset = 0
        return footer
    }()
}

extension SearchMoreViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorPage
    }
    override var nx_translucentNavigationBar: Bool {
        return true
    }
}
