//
//  ChatRootViewController.swift
//  MOSS
//

import MossClientUI
import UIKit
import NXNavigationExtension
import SnapKit
import Combine
import MossKit

class ChatRootViewController: BaseViewController {

    var manager: ChatManager?
    var historyMessageManager: FetchHistoryMessageManager?

    init() {
        super.init(nibName: nil, bundle: nil)
        if let keyPair = AccountServiceInstance()?.keyPair {
            manager = ChatManager(keyPair: keyPair)
            manager?.vc = self
        }
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        ChatMsgSendService.clearService()
        awakenCancellable?.cancel()
        statusCancellable?.cancel()
        manager = nil
        historyMessageManager?.cancelTask()
        historyMessageManager = nil
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .bgColorPage
        navigationItem.title = "se_select_mosavi_title".localized
        addAwakenObserver()
    }

    // MARK: Observer
    internal var statusCancellable: AnyCancellable?
    internal var historyMessageTaskStatus: FetchHistoryMessageManager.TaskStatus = .completed

    /// awakenStatus is .finish when initialized,
    /// so to make sure executeHistoryMessageTask runs after AwakenTasks, we need to check whether AwakenTasks has completed.
    internal var isRunningToFinish: Bool = false
    internal var _awakenStatus: AwakenTasksPublisher.Status = .finish
    internal var awakenStatus: AwakenTasksPublisher.Status {
        get {
            return _awakenStatus
        }
        set {
            if _awakenStatus == .running && newValue == .finish {
                // If it was running and is now finish, AwakenTasks has completed
                isRunningToFinish = true
            }
            _awakenStatus = newValue
        }
    }
    private var awakenCancellable: AnyCancellable?
    private func addAwakenObserver() {
        awakenStatus = AwakenTasksPublisher.shared.newsetEventFetchStatus
        historyMessageTaskStatus = AwakenTasksPublisher.shared.historyMessageTaskStatus
        refreshUI()
        awakenCancellable = AwakenTasksPublisher.shared.$newsetEventFetchStatus
            .removeDuplicates()
            .sink { [weak self] status in
                guard let self else { return }
                self.awakenStatus = status
                DispatchQueue.asyncMain {
                    self.refreshUI()
                }
                awakenStatusLinster()
            }

        statusCancellable = AwakenTasksPublisher.shared.$historyMessageTaskStatus
            .removeDuplicates()
            .sink { [weak self] status in
                guard let self else { return }
                self.historyMessageTaskStatus = status
                historyMessageTaskStatusLinster()
            }
    }

    // MARK: Public
    public func refreshUI(badgeCount: Int? = nil) {
        let _badgeCount = badgeCount ?? UIApplication.shared.applicationIconBadgeNumber
        if awakenStatus == .finish && _badgeCount > 0 {
            navigationItem.title = String(format: "universal_title_count_format".localized, awakenStatus.statusText, String(_badgeCount))
        } else if awakenStatus == .running {
            showLoadingText()
        } else {
            navigationItem.title = awakenStatus.statusText
        }
    }

    public func reloadData() {
        tableView.reloadData()
    }

    public func dismissMenuView() {
        MossFWMenu.shared.hide()
    }

    // MARK: Private
    private var loadingIndex = 0
    private weak var timer: Timer?
    @objc private func showLoadingText() {
        if timer != nil {
            return
        }
        self.timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self else {
                return
            }
            guard awakenStatus == .running else {
                timer?.invalidate()
                timer = nil
                return
            }
            let loadingTexts = AwakenTasksPublisher.Status.loadingTexts
            let index = (loadingIndex + 1) % loadingTexts.count
            navigationItem.title = loadingTexts[index]
            loadingIndex = index
        }
    }

    // MARK: UI
    override func setupSubviews() {
        navigationItem.setRightBarButton(UIBarButtonItem(customView: addButton), animated: false)
        view.addSubview(historyMessageLoadView)
        view.addSubview(tableView)
    }

    override func buildConstaints() {
        guard let nx_navigationBar else { return }
        historyMessageLoadView.snp.makeConstraints { make in
            make.top.equalTo(nx_navigationBar.snp.bottom)
            make.left.right.equalToSuperview()
        }
        tableView.snp.makeConstraints { make in
            make.top.equalTo(historyMessageLoadView.snp.bottom)
            make.left.right.equalToSuperview()
            make.bottom.equalToSuperview()
        }
    }

    lazy var addButton: CustomButton = {
        let button = CustomButton()
        button.image = .contactNavigationAdd
        button.sizeToFit()
        button.addTarget(self, action: #selector(addButtonAction), for: .touchUpInside)
        return button
    }()

    lazy var tableView: ChatTabTableView = {
        let tableView = ChatTabTableView()
        tableView.viewDelegate = self
        tableView.manager = manager
        return tableView
    }()

    lazy var historyMessageLoadView: ChatHistoryMessageLoadView = {
        let view = ChatHistoryMessageLoadView()
        view.delegate = self
        return view
    }()
}

extension ChatRootViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorPage
    }
}

extension AwakenTasksPublisher.Status {
    var statusText: String {
        switch self {
        case .running:
            return "chats_status_loading".localized + "..."
        case .finish, .connected:
            return "se_select_mosavi_title".localized
        case .networkError:
            return "chats_status_disconnected".localized
        case .connecting:
            return "chats_status_connecting".localized
        }
    }

    static var loadingTexts: [String] {
        let prefix = "chats_status_loading".localized
        return ["\(prefix).", "\(prefix)..", "\(prefix)..."]
    }
}
