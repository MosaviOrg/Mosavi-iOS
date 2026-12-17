//
//  MomentsFeedViewController .swift
//  MOSS
//

import MossClientUI
import MossClientDB
import MJRefresh
import MossKit
import NXNavigationExtension
import MossNostrKit
import SnapKit

class MomentsFeedViewController: BaseViewController {
    /// If not called again within 0.1s, perform the refresh
    internal let reloadDataDebouncer = Debouncer(interval: 0.1)

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    init() {
        super.init(nibName: nil, bundle: nil)
        configManager()
        initData()
    }

    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private(set) var manager: MomentsFeedManager?
    private func configManager() {
        guard let keyPair = AccountServiceInstance()?.keyPair else {
            return
        }

        let config = MomentsFeedManagerConfig(keyPair: keyPair, source: source)
        let manager = MomentsFeedManager(config: config)
        manager.delegate = self
        self.manager = manager
    }

    // MARK: - Override

    var source: MomentsPostSource { .square }
    var momentsTitle: String? {
        "moments_title_generic".localized
    }
    var momentsPubkey: String? {
        AccountServiceInstance()?.loginPubkey
    }

    // MARK: - Life Cycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .bgColorContainer
        topGradientLayer.frame = CGRect(x: 0, y: 0, width: view.bounds.width, height: 120)
        adjustNavigationBar(offsetY: tableView.contentOffset.y)

        enableFooterLoadMore(enable: true)
        refreshData(delayReturn: true)
        refreshView.beginRefreshing()
        fetchPrivacySettings()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        inputBar.viewDidAppear()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        inputBar.viewWillDisappear()
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        manager?.rebuildAttributedText()
        reloadData()
    }

    // MARK: - Table View Data

    /// Updated in sync with the full-table refresh, to avoid the data source structure changing during a partial update.
    var sectionTypes: [MomentsFeedCellType] = [.header, .post]
    var postList: [MomentsPostModel] = []

    // MARK: - Subviews

    var navigationAlpha: CGFloat = 0.0
    var barTintColor: UIColor = .white100
    /// Custom view on the right of the navigation bar
    var rightBarButtonItem: UIBarButtonItem? {
        return nil
    }

    override func setupSubviews() {
        navigationItem.rightBarButtonItem = rightBarButtonItem
        view.addSubview(tableView)
        view.layer.addSublayer(topGradientLayer)
        view.addSubview(inputBar)
    }

    override func buildConstaints() {
        tableView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        inputBar.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalTo(view.snp.bottom)
            make.height.equalTo(MomentsPostBaseUI.Input.defaultHeight)
        }
    }

    lazy var topGradientLayer: CAGradientLayer = {
        let gradientLayer = CAGradientLayer()
        gradientLayer.colors = [
            UIColor.black.withAlphaComponent(0.3).cgColor,
            UIColor.clear.cgColor
        ]
        gradientLayer.locations = [0.0, 1.0]
        gradientLayer.startPoint = CGPoint(x: 0.5, y: 0.0)
        gradientLayer.endPoint = CGPoint(x: 0.5, y: 1.0)
        return gradientLayer
    }()

    lazy var cameraItem: CustomButton = {
        let button = CustomButton()
        button.image = .momentsNavCamera
        button.hitTestEdgeInsets = .init(top: -8, left: -8, bottom: -8, right: -8)
        button.addTarget(self, action: #selector(cameraButtonTapped), for: .touchUpInside)
        button.snp.makeConstraints { make in
            make.width.height.equalTo(24.0).priority(.high)
        }
        return button
    }()

    lazy var tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .plain)
        tableView.backgroundColor = .clear
        tableView.delegate = self
        tableView.dataSource = self
        tableView.separatorStyle = .none
        tableView.sectionHeaderTopPadding = 0.0
        tableView.contentInsetAdjustmentBehavior = .never
        tableView.keyboardDismissMode = .onDrag
        tableView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: SAFE_AREA_INSETS.bottom, right: 0)
        MomentsFeedCellType.allCases.forEach { cellType in
            tableView.register(cellType.cellClass, forCellReuseIdentifier: cellType.cellIdentifier)
        }
        return tableView
    }()

    lazy var refreshView: MomentsFeedRefreshView = {
        let view = MomentsFeedRefreshView()
        view.refreshingAction = { [weak self] in
            self?.refreshData(delayReturn: true)
        }
        return view
    }()

    /// Scroll loading component
    lazy var loadFooter: MomentsFeedRefreshFooter = {
        let footer = MomentsFeedRefreshFooter(refreshingTarget: self, refreshingAction: #selector(beginFooterLoadMore))
        footer.setTitle("", for: .idle)
        footer.setTitle("universal_loading".localized, for: .refreshing)
        footer.setTitle("", for: .noMoreData)
        footer.stateLabel?.font = .pingFangRegular(ofSize: .bodyMedium)
        footer.stateLabel?.textColor = .textColorPlaceholder
        footer.stateLabel?.isHidden = false
        footer.labelLeftInset = 16

        return footer
    }()

    lazy var inputBar: MomentsPostInputBar = {
        let bar = MomentsPostInputBar()
        bar.keyboardOffset = MomentsPostBaseUI.Input.defaultHeight
        bar.delegate = self
        return bar
    }()
}

extension MomentsFeedViewController {
    override var nx_barTintColor: UIColor? {
        return barTintColor
    }
    override var nx_backImage: UIImage? {
        return UIImage.backBlack24.withRenderingMode(.alwaysTemplate)
    }
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorPage.withAlphaComponent(navigationAlpha)
    }
}
