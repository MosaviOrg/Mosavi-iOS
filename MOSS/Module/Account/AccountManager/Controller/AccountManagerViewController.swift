//
//  AccountManagerController.swift
//  MOSS
//

import MossClientUI
import MossKit
import NXNavigationExtension
import SnapKit

/// Multi-account management page
class AccountManagerViewController: BaseViewController {
    enum ActionMode {
        case switchAccount
        case manage
    }

    private let tableViewMargin: CGFloat = 20
    /// Maximum number of accounts
    internal var MAX_ACCOUNT_COUNT: Int {
        let buildConfig = AppTool.buildConfig
        switch buildConfig {
        case .debug:
            return 999
        case .release:
            return 5
        }
    }

    internal var actionMode: ActionMode = .switchAccount {
        didSet {
            tableView.reloadData()
            setupNavigation()
        }
    }
    internal var loginViewModel: AccountLoginViewModel?
    internal var loadingView: AccountLoginLoadingView?

    deinit {
        // remove observer
        NotificationCenter.default.removeObserver(self)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .bgColorPage
        accounts = AccountManager.shared.getAccountList()
        setupNavigation()
        addObservers()
    }

    override func setupSubviews() {
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(UIEdgeInsets(top: 0, left: tableViewMargin, bottom: 0, right: tableViewMargin))
        }
    }

    private func setupNavigation() {
        if actionMode == .switchAccount {
            navigationItem.setRightBarButton(UIBarButtonItem(customView: managerButton), animated: false)
        } else {
            navigationItem.setRightBarButton(UIBarButtonItem(customView: cancelButtonItem), animated: false)
        }
    }

    internal var accounts: [UserAccount] = [] {
        didSet {
            tableView.reloadData()
        }
    }

    // MARK: - Observer
    func addObservers() {
        NotificationCenter.default.addObserver(self, selector: #selector(reloadData), name: .AccountListDidUpdate, object: nil)
    }

    @objc func reloadData() {
        accounts = AccountManager.shared.getAccountList()

        // After operations on the management page, if no accounts remain, go to the welcome page
        if accounts.isEmpty {
            let welcomeVC = StartUpWelcomeViewController()
            navigationController?.setViewControllers([welcomeVC], animated: true)
        }
    }

    // MARK: - UI
    lazy var managerButton: CustomButton = {
        let button = CustomButton()
        button.titleText = "multi_account_manage".localized
        button.titleColor = .textColorSecondary
        button.titleFont = .pingFangSemibold(ofSize: .titleMedium)
        button.addTarget(self, action: #selector(managerButtonAction), for: .touchUpInside)
        return button
    }()

    lazy var cancelButtonItem: CustomButton = {
        let button = CustomButton()
        button.titleText = "universal_cancel_button".localized
        button.titleColor = .textColorSecondary
        button.titleFont = .pingFangSemibold(ofSize: .titleMedium)
        button.addTarget(self, action: #selector(cancelButtonAction), for: .touchUpInside)
        return button
    }()

    lazy var tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .plain)
        tableView.backgroundColor = .clear
        tableView.delegate = self
        tableView.dataSource = self
        tableView.separatorStyle = .none
        tableView.showsVerticalScrollIndicator = false
        tableView.showsHorizontalScrollIndicator = false
        tableView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 32, right: 0)
        AccountManagerCellType.allCases.forEach { cellType in
            tableView.register(cellType.cellClass, forCellReuseIdentifier: cellType.cellIdentifier)
        }
        return tableView
    }()

}

extension AccountManagerViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorPage
    }
}
