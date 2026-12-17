//
//  ChatNotificationListViewController.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

class ChatNotificationListViewController: BaseViewController {
    var manager: ChatNotificationListManager {
        fatalError("Subclasses must provide a notification manager.")
    }

    var pageTitle: String {
        fatalError("Subclasses must provide a page title.")
    }

    var clearConfirmText: String {
        fatalError("Subclasses must provide a clear confirm text.")
    }

    var notMemberToastText: String {
        fatalError("Subclasses must provide a not-member toast text.")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = pageTitle
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "group_notice_clear_button".localized,
            style: .plain,
            target: self,
            action: #selector(clearAction)
        )
        navigationItem.rightBarButtonItem?.tintColor = .textColorSecondary
        view.backgroundColor = .bgColorPage
        reloadData(showLoading: true)
    }

    // MARK: - Data

    func reloadData(showLoading: Bool = false) {
        Task { [weak self] in
            guard let self else { return }
            if showLoading {
                await MainActor.run { [weak self] in
                    self?.beginLoading()
                }
            }
            await manager.reload()
            await MainActor.run { [weak self] in
                guard let self else { return }
                tableView.reloadData()
                updateEmptyState()
                if showLoading {
                    endLoading()
                }
            }
        }
    }

    func updateEmptyState() {
        if manager.cellModels.isEmpty {
            tableView.addEmptyView(emptyImage: .noData, emptyText: "contacts_tab_group_notices_page_empty_text".localized)
            tableView.isScrollEnabled = false
        } else {
            tableView.removeEmptyView()
            tableView.isScrollEnabled = true
        }
    }

    // MARK: - UI

    override func setupSubviews() {
        view.addSubview(tableView)
    }

    override func buildConstaints() {
        guard let nx_navigationBar else { return }
        tableView.snp.makeConstraints { make in
            make.top.equalTo(nx_navigationBar.snp.bottom)
            make.left.bottom.right.equalToSuperview()
        }
    }

    lazy var tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .plain)
        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = ChatNotificationListCell.cellHeight
        tableView.estimatedRowHeight = ChatNotificationListCell.cellHeight
        tableView.register(ChatNotificationListCell.self, forCellReuseIdentifier: ChatNotificationListCell.cellIdentifier)
        return tableView
    }()

    func handlePendingTransferNoticeAction(chatId: String) {
        fatalError("Subclasses must handle pending transfer notices.")
    }
}

extension ChatNotificationListViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorPage
    }

    override var nx_shadowColor: UIColor? {
        return .bgColorSecondarycontainerActive
    }
}
