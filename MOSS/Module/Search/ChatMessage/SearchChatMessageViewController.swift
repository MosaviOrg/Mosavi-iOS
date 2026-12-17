//
//  SearchChatMessageViewController.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import Foundation
import SnapKit
import MJRefresh
import MossKit

class SearchChatMessageViewController: BaseViewController {
    enum PageFrom {
        case search
        case chatDetail
    }
    struct Configuration {
        let chatID: String
        let pageFrom: PageFrom
        let initSearchText: String?
    }

    // MARK: - Init

    let config: Configuration
    let manager = SearchManager()
    init(config: Configuration) {
        self.config = config
        searchText = config.initSearchText
        super.init(nibName: nil, bundle: nil)
        initChat()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    var chatEntity: ChatEntity?
    var metadata: SearchMetadataProtocol?
    private func initChat() {
        chatEntity = ChatOpr.shared.find(id: config.chatID)
        guard let chatEntity else {
            return
        }
        switch chatEntity.type {
        case .dm:
            metadata = UserMetadataOpr.shared.find(pubkey: chatEntity.id)
        case .channel:
            metadata = ChannelMetadataOpr.shared.find(id: chatEntity.id)
        case .group:
            metadata = GroupMetadataOpr.shared.find(id: chatEntity.id)
        case .team:
            break
        }
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .bgColorPage
        beginSearch()
        if config.pageFrom == .chatDetail {
            searchBar.searchTextField.becomeFirstResponder()
        }
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        searchBar.searchTextField.resignFirstResponder()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        quickSearchTipLabel.text = "chat_media_search_placeholder".localized
        mediaEntryButton.setTitle("chat_media_gallery_title".localized, for: .normal)
    }

    // MARK: - Search

    let searchLimit = 20
    var searchText: String?
    var models: [SearchMessageModel] = []

    var numberOfHeaderCell = 0
    var data: [SearchResultCellType] = []

    func beginSearch() {
        updateQuickSearchEntryVisibility()
        guard let searchText else {
            return
        }
        manager.searchInChat(
            chatId: config.chatID,
            text: searchText,
            completion: { [weak self] msgModels in
                guard let self else { return }
                models = msgModels
                reloadData()
                if msgModels.count < searchLimit {
                    enableLoadMore(enable: false)
                } else {
                    enableLoadMore(enable: true)
                }
            })
    }

    func clearSearch() {
        searchText = nil
        updateQuickSearchEntryVisibility()
        reloadData()
    }

    private func updateQuickSearchEntryVisibility() {
        quickSearchEntryView.isHidden = config.pageFrom != .chatDetail
            || !isEmptyString(searchText)
    }

    @objc private func mediaEntryButtonAction() {
        guard let chatEntity else { return }
        let listViewController = ChatMediaListViewController(
            chatID: config.chatID,
            chatType: chatEntity.type
        )
        navigationController?.pushViewController(listViewController, animated: true)
    }

    // MARK: - Subview

    override func setupSubviews() {
        view.addSubview(searchBar)
        view.addSubview(tableView)
        view.addSubview(quickSearchEntryView)
    }

    override func buildConstaints() {
        searchBar.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.height.equalTo(SearchBaseUI.Bar.height + SAFE_AREA_INSETS.top)
            make.top.equalToSuperview()
        }
        tableView.snp.makeConstraints { make in
            make.top.equalTo(searchBar.snp.bottom)
            make.left.right.bottom.equalToSuperview()
        }
        quickSearchEntryView.snp.makeConstraints { make in
            make.top.equalTo(searchBar.snp.bottom).offset(32.0)
            make.left.right.equalToSuperview().inset(16.0)
            make.height.equalTo(62.0)
        }
        quickSearchTipLabel.snp.makeConstraints { make in
            make.top.equalToSuperview()
            make.left.right.equalToSuperview().inset(8.0)
            make.height.equalTo(18.0)
        }
        mediaEntryButton.snp.makeConstraints { make in
            make.top.equalTo(quickSearchTipLabel.snp.bottom)
            make.left.right.equalToSuperview().inset(8.0)
            make.height.equalTo(44.0)
        }
    }

    lazy var quickSearchEntryView: UIView = {
        let view = UIView()
        view.addSubview(quickSearchTipLabel)
        view.addSubview(mediaEntryButton)
        return view
    }()

    lazy var quickSearchTipLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .bodyMedium)
        label.textColor = .textColorPlaceholder
        label.textAlignment = .center
        label.text = "chat_media_search_placeholder".localized
        return label
    }()

    lazy var mediaEntryButton: UIButton = {
        let button = UIButton(type: .custom)
        button.titleLabel?.font = .pingFangSemibold(ofSize: .titleMedium)
        button.setTitleColor(.friend3, for: .normal)
        button.setTitle("chat_media_gallery_title".localized, for: .normal)
        button.addTarget(self, action: #selector(mediaEntryButtonAction), for: .touchUpInside)
        return button
    }()

    lazy var searchBar: SearchBar = {
        let showBackButton = config.pageFrom == .search
        let config = SearchBarConfiguration(initSearchText: config.initSearchText, showBackButton: showBackButton)
        let bar = SearchBar(config: config)
        bar.searchDidBackBlock = { [weak self] in
            guard let self else { return }
            navigationController?.popViewController(animated: true)
        }
        bar.searchDidCancelBlock = { [weak self] in
            guard let self else { return }
            if self.config.pageFrom == .search {
                navigationController?.popToRootViewController(animated: true)
            } else {
                navigationController?.popViewController(animated: true)
            }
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

extension SearchChatMessageViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorPage
    }
    override var nx_translucentNavigationBar: Bool {
        return true
    }
}
