//
//  SettingsBlockListViewController.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import UIKit
import NXNavigationExtension
import SnapKit
import MossKit

class SettingsBlockListViewController: BaseViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .bgColorPage
        navigationItem.title = "settings_blocked_list".localized
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        tableView.refreshBlockList()
        if searchBar.isHidden {
            navigationController?.navigationBar.alpha = 1.0
        } else {
            navigationController?.navigationBar.alpha = 0.0
        }
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.navigationBar.alpha = 1.0
    }

    // MARK: - UI

    override func setupSubviews() {
        view.addSubview(tableView)
        if let resultView {
            view.addSubview(resultView)
        }
        nx_navigationBar?.contentViewEdgeInsets = .zero
        nx_navigationBar?.contentView.addSubview(searchBar)
    }

    override func buildConstaints() {
        guard let navigationBar = nx_navigationBar else {
            return
        }
        searchBar.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
            make.height.equalTo(ContactTabBaseUI.SearchCellHeight)
        }
        tableView.snp.makeConstraints { make in
            make.top.equalTo(navigationBar.snp.bottom)
            make.left.right.bottom.equalToSuperview()
        }
        resultView?.snp.makeConstraints { make in
            make.top.equalTo(searchBar.snp.bottom)
            make.left.right.bottom.equalTo(tableView)
        }
    }

    lazy var searchBar: MossSearchBar = {
        let bar = MossSearchBar()
        bar.isHidden = true
        bar.alpha = 0.0
        bar.delegate = self
        return bar
    }()

    lazy var tableView: BlockListTableView = {
        let tableView = BlockListTableView()
        tableView.listDelegate = self
        return tableView
    }()

    lazy var resultView: SearchResultView? = {
        let config = SearchResultViewConfiguration(
            searchType: .block,
            viewType: .normal,
            cancelSearchBlock: { [weak self] in
                self?.endSearch()
            },
            completeContactSelect: { [weak self] userPubkey in
                self?.enterUserProfile(userPubkey: userPubkey)
            })
        let resultView = SearchServiceInstance()?.buildSearchResultView(config: config)
        resultView?.isHidden = true
        return resultView
    }()
}

extension SettingsBlockListViewController: MossSearchBarDelegate {
    func searchBarCancelButtonClicked(_ searchBar: MossSearchBar) {
        resultView?.search(text: nil)
        endSearch()
    }

    func searchBar(_ searchBar: MossSearchBar, textDidChange searchText: String) {
        resultView?.search(text: searchBar.text)
    }

    func searchBarSearchButtonClicked(_ searchBar: MossSearchBar) {
        resultView?.search(text: searchBar.text)
        searchBar.resignFirstResponder()
    }
}

extension SettingsBlockListViewController: BlockListTableViewDelegate {
    func didSelectedSearch() {
        beginSearch()
    }

    func didSelectedUser(user: UserMetadataEntity) {
        enterUserProfile(userPubkey: user.pubkey)
    }
}

extension SettingsBlockListViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorPage
    }
}
