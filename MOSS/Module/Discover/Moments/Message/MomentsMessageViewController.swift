//
//  MomentsMessageViewController.swift
//  MOSS
//

import MossClientUI
import MossClientNet

import MJRefresh
import MossKit
import SnapKit

extension MomentsMessageViewController {
    struct Configuration {
        let type: MomentsMessagePageType
    }
}

class MomentsMessageViewController: BaseViewController {
    let LIMIT = 20
    let config: Configuration

    var messageList: [MomentsMessageModel] = []
    /// Last read time before entering the page, used for scroll loading on the new-messages page
    var lastReadAtBeforeIntoVC: Int64?

    var pageType: MomentsMessagePageType {
        return config.type
    }

    var apiService: MossApiService? {
        return momentsService?.apiService
    }

    init(config: Configuration) {
        self.config = config
        super.init(nibName: nil, bundle: nil)
    }

    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = config.type.title
        view.backgroundColor = .bgColorPage
        enableFooterLoadMore(enable: true)
        Task {
            initData()
        }
    }

    override func setupSubviews() {
        super.setupSubviews()
        view.addSubview(tableView)
    }

    override func buildConstaints() {
        super.buildConstaints()
        tableView.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top)
            make.left.right.bottom.equalToSuperview()
        }
    }

    lazy var tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .plain)
        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.showsVerticalScrollIndicator = true
        tableView.showsHorizontalScrollIndicator = false
        tableView.contentInsetAdjustmentBehavior = .never
        tableView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: SAFE_AREA_INSETS.bottom, right: 0)
        tableView.dataSource = self
        tableView.delegate = self

        MomentsMessageCellType.allCases.forEach { cellType in
            tableView.register(cellType.cellClass, forCellReuseIdentifier: cellType.cellIdentifier)
        }

        return tableView
    }()

    /// Scroll loading component
    lazy var loadFooter: MJRefreshAutoNormalFooter = {
        let footer = MJRefreshAutoNormalFooter(refreshingTarget: self, refreshingAction: #selector(beginFooterLoadMore))
        footer.setTitle("", for: .idle)
        footer.setTitle("universal_loading".localized, for: .refreshing)
        footer.setTitle("", for: .noMoreData)
        footer.stateLabel?.font = .pingFangRegular(ofSize: .bodyMedium)
        footer.stateLabel?.textColor = .textColorPlaceholder
        footer.stateLabel?.isHidden = false
        footer.labelLeftInset = 16

        return footer
    }()
}

extension MomentsMessageViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorPage
    }
}
