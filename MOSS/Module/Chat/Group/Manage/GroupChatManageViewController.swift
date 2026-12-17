//
//  GroupChatManageViewController.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import Foundation
import SnapKit
import NXNavigationExtension

class GroupChatManageViewController: BaseViewController {

    let groupId: String
    var groupEntity: GroupMetadataEntity
    var selfMemberEntity: GroupMemberEntity
    init(groupEntity: GroupMetadataEntity, selfMemberEntity: GroupMemberEntity) {
        self.groupId = groupEntity.id
        self.groupEntity = groupEntity
        self.selfMemberEntity = selfMemberEntity
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = "group_manage_group_title".localized
        view.backgroundColor = .bgColorPage
        addObservers()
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
        if let groupEntity = GroupMetadataOpr.shared.find(id: groupId) {
            self.groupEntity = groupEntity
        }
        if let selfMemberEntity = GroupMemberOpr.shared.findSelf(groupId: groupId) {
            self.selfMemberEntity = selfMemberEntity
        }
        tableView.reloadData()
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
        tableView.delegate = self
        tableView.dataSource = self
        tableView.separatorStyle = .none
        ChatDetailCellType.allCases.forEach { type in
            tableView.register(type.cellClass, forCellReuseIdentifier: type.cellIdentifier)
        }
        return tableView
    }()
}

extension GroupChatManageViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorPage
    }
    override var nx_shadowColor: UIColor? {
        return .bgColorSecondarycontainerActive
    }
}
