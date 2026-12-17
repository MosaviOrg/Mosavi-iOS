//
//  ContactListBaseViewController.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

class ContactListBaseViewController: BaseViewController {

    // MARK: - Init

    let config: PresentContactListConfiguration
    init(config: PresentContactListConfiguration) {
        self.config = config
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Override

    var navigationBar: UIView? {
        return nx_navigationBar
    }

    var listViewBottomInset: CGFloat {
        return 0
    }

    var listViewType: ContactListTableView.ViewType {
        return .normal
    }

    var searchViewType: SearchResultViewConfiguration.ViewType {
        return .normal
    }

    // MARK: - Life Cycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .bgColorPage
    }

    override func setupSubviews() {
        view.addSubview(tableView)
        if let resultView {
            view.addSubview(resultView)
        }
        view.addSubview(searchBar)
    }

    override func buildConstaints() {
        guard let navigationBar else {
            return
        }
        searchBar.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
            make.height.equalTo(ContactTabBaseUI.SearchCellHeight)
        }
        tableView.snp.makeConstraints { make in
            make.top.equalTo(navigationBar.snp.bottom)
            make.left.right.equalToSuperview()
            make.bottom.equalToSuperview().inset(listViewBottomInset)
        }
        resultView?.snp.makeConstraints { make in
            make.top.equalTo(searchBar.snp.bottom)
            make.left.right.bottom.equalTo(tableView)
        }
    }

    // MARK: - SubView

    lazy var searchBar: MossSearchBar = {
        let bar = MossSearchBar()
        bar.isHidden = true
        bar.alpha = 0.0
        bar.delegate = self
        return bar
    }()

    lazy var tableView: ContactListTableView = {
        let tableView = ContactListTableView(viewType: listViewType)
        tableView.listDelegate = self
        return tableView
    }()

    lazy var resultView: SearchResultView? = {
        let config = SearchResultViewConfiguration(
            searchType: .contact,
            viewType: searchViewType,
            cancelSearchBlock: { [weak self] in
                self?.endSearch()
            },
            prepareUserSelect: { [weak self] pubkey in
                guard let self else { return false }
                return prepareUserSelect(pubkey: pubkey)
            },
            checkContactSelect: { [weak self] pubkey in
                guard let self else { return true }
                return checkContactSelect(pubkey: pubkey)
            },
            completeContactSelect: { [weak self] pubkey in
                self?.searchSelectedContact(pubkey: pubkey)
            })
        let resultView = SearchServiceInstance()?.buildSearchResultView(config: config)
        resultView?.isHidden = true
        return resultView
    }()
}
