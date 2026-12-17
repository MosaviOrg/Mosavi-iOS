//
//  DMChatDetailViewController.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import SnapKit
import MossKit

class DMChatDetailViewController: BaseViewController {

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    let pubkeyHex: String
    init(pubkeyHex: String) {
        self.pubkeyHex = pubkeyHex
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    var chatOperator: ChatOperator?
    var chatEntity: ChatEntity?
    var userEntity: UserMetadataEntity?

    override func viewDidLoad() {
        if let keyPair = AccountServiceInstance()?.keyPair {
            chatOperator = ChatOperator(keyPair: keyPair)
        }
        navigationItem.title = "chat_details_title".localized
        view.backgroundColor = .bgColorChatlistBackground

        super.viewDidLoad()
        setupBackView()
        reloadData()
        addChatObserver()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        headerBackView.width = tableView.width
    }

    func reloadData() {
        chatEntity = ChatOpr.shared.find(id: pubkeyHex)
        userEntity = UserMetadataOpr.shared.find(pubkey: pubkeyHex)
        tableView.reloadData()
    }

    var isSelf: Bool {
        return pubkeyHex == AccountServiceInstance()?.keyPair?.publicKeyHex
    }

    // MARK: - Observer

    func addChatObserver() {
        NotificationCenter.default.addObserver(self, selector: #selector(chatDidUpserted(_:)), name: .ChatDidUpserted, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(chatDidUpserted(_:)), name: .ChatMetadataDidUpserted, object: nil)
    }

    @objc private func chatDidUpserted(_ notification: Notification) {
        guard let pubkey = notification.object as? String, pubkey == pubkeyHex else {
            return
        }
        DispatchQueue.asyncMain { [weak self] in
            self?.reloadData()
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

    var headerBackView = UIView()
    private func setupBackView() {
        headerBackView.backgroundColor = .bgColorContainer
        tableView.addSubview(headerBackView)
    }

    lazy var tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .plain)
        tableView.backgroundColor = .clear
        tableView.delegate = self
        tableView.dataSource = self
        tableView.separatorStyle = .none
        ChatDetailCellType.allCases.forEach { type in
            tableView.register(type.cellClass, forCellReuseIdentifier: type.cellIdentifier)
        }
        return tableView
    }()
}

extension DMChatDetailViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorContainer
    }
}
