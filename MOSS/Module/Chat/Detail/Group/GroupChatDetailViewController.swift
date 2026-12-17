//
//  GroupChatDetailViewController.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import MossKit
import SnapKit

class GroupChatDetailViewController: BaseViewController {

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    let groupId: String
    init(groupId: String) {
        self.groupId = groupId
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    var chatOperator: ChatOperator?
    var chatEntity: ChatEntity?
    var groupEntity: GroupMetadataEntity?
    var selfMemberEntity: GroupMemberEntity?
    var memberPubkeyList: [String]?
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = "group_detail_title".localized
        view.backgroundColor = .bgColorChatlistBackground
        if let keyPair = AccountServiceInstance()?.keyPair {
            chatOperator = ChatOperator(keyPair: keyPair)
        }
        setupBackView()
        reloadData()
        addObservers()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        headerBackView.width = tableView.width
    }

    // MARK: - Observer

    func addObservers() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(groupDidUpdate(_:)),
            name: .GroupMetadataEntityDidUpserted,
            object: nil)
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(groupDidUpdate(_:)),
            name: .GroupMemberDidUpserted,
            object: nil)
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(groupDidUpdate(_:)),
            name: .ChatDidUpserted,
            object: nil)
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(groupDidUpdate(_:)),
            name: .ChatMetadataDidUpserted,
            object: nil
        )
    }

    @objc private func groupDidUpdate(_ notification: Notification) {
        guard let id = notification.object as? String, id == groupId else {
            return
        }
        DispatchQueue.asyncMain { [weak self] in
            self?.reloadData()
        }
    }

    func reloadData() {
        chatEntity = ChatOpr.shared.find(id: groupId)
        groupEntity = GroupMetadataOpr.shared.find(id: groupId)
        selfMemberEntity = GroupMemberOpr.shared.findSelf(groupId: groupId)
        let memberList = GroupMemberOpr.shared.find(id: groupId)
        memberPubkeyList = memberList.compactMap { entity in
            return entity.pubkey
        }
        navigationItem.title = "group_detail_title".localized + "(\(memberList.count))"
        tableView.reloadData()
        if selfMemberEntity == nil {
            headerBackView.isHidden = true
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

extension GroupChatDetailViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorContainer
    }
}
