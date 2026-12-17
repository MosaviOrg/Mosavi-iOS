//
//  SearchRootResultView.swift
//  MOSS
//

import MossClientUI
import SnapKit
import MossKit
import MossNostrKit

protocol SearchRootResultViewDelegate: AnyObject {
    func searchResultView(_ resultView: SearchRootResultView, modeleSelectable model: SearchBaseModel) -> Bool
    func searchResultView(_ resultView: SearchRootResultView, didSelectModel model: SearchBaseModel)
    func searchResultView(_ resultView: SearchRootResultView, didSelectMore cellType: SearchResultCellType)
}

class SearchRootResultView: BaseView {

    enum ViewType {
        case normal
        case multiSelect
    }

    weak var delegate: SearchRootResultViewDelegate?

    let viewType: ViewType
    init(viewType: ViewType = .normal) {
        self.viewType = viewType
        super.init(frame: .zero)
        backgroundColor = .bgColorPage
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Data

    var searchText: String?

    var contactModels: [SearchUserModel] = []
    var groupModels: [SearchGroupModel] = []
    var channelModels: [SearchChannelModel] = []
    var unjoinedChannelModels: [SearchChannelModel] = []
    var chatMsgModels: [SearchBaseModel] = []
    var numberOfModelBeforeGroup: Int = 0
    var numberOfModelBeforeChannel: Int = 0
    var numberOfModelBeforeUnjoinedChannel: Int = 0
    var numberOfModelBeforeChat: Int = 0
    var data: [SearchResultCellType] = []

    // MARK: - UI

    override func setupSubviews() {
        addSubview(tableView)
    }

    override func buildConstraints() {
        tableView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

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
}
