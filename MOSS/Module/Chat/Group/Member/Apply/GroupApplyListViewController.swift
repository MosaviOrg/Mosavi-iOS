//
//  GroupApplyListViewController.swift
//  MOSS
//

import MossClientUI
import Foundation
import NXNavigationExtension
import SnapKit
import MossKit

class GroupApplyListViewController: BaseViewController {

    let groupId: String
    let viewModel: GroupApplyListViewModel
    init(groupId: String) {
        self.groupId = groupId
        self.viewModel = GroupApplyListViewModel(groupId: groupId)
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .bgColorPage
        navigationItem.title = "group_select_member_list_title_join_request".localized
        navigationItem.rightBarButtonItem = .init(title: "chat_message_menu_select_all".localized, style: .plain, target: self, action: #selector(selectAllAction))
        navigationItem.rightBarButtonItem?.tintColor = .friend3
        reloadApplyList()
    }

    // MARK: - Data

    private func reloadApplyList() {
        Task { @MainActor in
            await viewModel.loadApplyList()
            await MainActor.run {
                tableView.reloadData()
                if viewModel.applyData.isEmpty {
                    view.addEmptyView(emptyImage: .defaultData, emptyText: "empty_list_join_group_request".localized)
                    tableView.isHidden = true
                    bottomBackView.isHidden = true
                } else {
                    view.removeEmptyView()
                    tableView.isHidden = false
                    bottomBackView.isHidden = false
                }
            }
        }
    }

    // MARK: - UI

    override func setupSubviews() {
        view.addSubview(tableView)
        view.addSubview(bottomBackView)
        bottomBackView.addSubview(bottomView)
    }

    override func buildConstaints() {
        tableView.snp.makeConstraints { make in
            if let nx_navigationBar {
                make.top.equalTo(nx_navigationBar.snp.bottom)
            }
            make.left.right.equalToSuperview()
            make.bottom.equalTo(bottomBackView.snp.top)
        }
        bottomBackView.snp.makeConstraints { make in
            make.left.bottom.right.equalToSuperview()
            make.height.equalTo(ChatSelectBottomView.height + SAFE_AREA_INSETS.bottom)
        }
        bottomView.snp.makeConstraints { make in
            make.left.top.right.equalToSuperview()
            make.height.equalTo(ChatSelectBottomView.height)
        }
    }

    lazy var tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .plain)
        tableView.separatorStyle = .none
        tableView.sectionHeaderTopPadding = 0.0
        tableView.contentInset = .init(top: 0, left: 0, bottom: 32, right: 0)
        tableView.delegate = self
        tableView.dataSource = self
        ChatMemberListCellType.allCases.forEach { type in
            tableView.register(type.cellClass, forCellReuseIdentifier: type.cellIdentifier)
        }
        tableView.register(ChatMemberListSectionHeader.self, forHeaderFooterViewReuseIdentifier: ChatMemberListSectionHeader.headerIdentifier)
        return tableView
    }()

    lazy var bottomBackView: UIView = {
        let view = UIView()
        view.backgroundColor = .bgColorSecondarycontainer
        return view
    }()

    lazy var bottomView: ChatSelectBottomView = {
        let view = ChatSelectBottomView()
        view.alwaysEnableDone = true
        view.delegate = self
        return view
    }()
}

extension GroupApplyListViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorPage
    }

    override var nx_shadowColor: UIColor? {
        return .bgColorSecondarycontainerActive
    }
}
