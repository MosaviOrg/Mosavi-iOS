//
//  GenericSearchResultView.swift
//  MOSS
//

import MossClientUI
import UIKit
import SnapKit
import MossKit

/// Generic search result view; supports searching contacts, blocklist, groups, etc.
class GenericSearchResultView: BaseView, SearchResultViewProtocol {

    let config: SearchResultViewConfiguration
    required init(config: SearchResultViewConfiguration) {
        self.config = config
        super.init(frame: .zero)
        reloadData()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Search

    let manager = SearchManager()
    var searchText: String?
    var models: [SearchBaseModel] = []

    func search(text: String?) {
        if let text, text.count > 0 {
            beginSearch(text: text)
        } else {
            clearSearch()
        }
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
        view.backgroundColor = .black26
        let tap = UITapGestureRecognizer.gestureRecognizer { [weak self] _ in
            self?.config.cancelSearchBlock?()
        }
        view.addGestureRecognizer(tap)
        return view
    }()

    lazy var tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .plain)
        tableView.backgroundColor = .bgColorContainer
        tableView.delegate = self
        tableView.dataSource = self
        tableView.separatorStyle = .none
        tableView.sectionHeaderHeight = 0.0
        tableView.isHidden = true
        tableView.keyboardDismissMode = .onDrag
        SearchResultCellType.allCases.forEach { type in
            tableView.register(type.cellClass, forCellReuseIdentifier: type.cellIdentifier)
        }
        return tableView
    }()
}
