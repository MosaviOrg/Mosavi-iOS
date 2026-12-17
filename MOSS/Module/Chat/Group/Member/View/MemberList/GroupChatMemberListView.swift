//
//  GroupChatMemberListView.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import Foundation
import SnapKit

protocol GroupChatMemberListViewDelegate: AnyObject {
    func didSelectedSearch()
    func didSelectedContact(model: ChatMemberModel)

    /// Optional
    func didUnselectedContact(model: ChatMemberModel)

    /// Optional. Validates before selecting; returning false keeps the item unselected.
    func shouldSelectContact(model: ChatMemberModel) -> Bool

    /// Optional, default return unselect
    func getMemberModelState(pubkey: String) -> ChatMemberModel.State

    /// Only for mention view
    func didSelectedMentionAll()
}

extension GroupChatMemberListViewDelegate {
    func didUnselectedContact(model: ChatMemberModel) {}
    func shouldSelectContact(model: ChatMemberModel) -> Bool {
        return true
    }
    func getMemberModelState(pubkey: String) -> ChatMemberModel.State {
        return .unselect
    }
    func didSelectedMentionAll() {}
}

/// Group member list view, supports single and multiple selection
/// Single selection: Mention, owner transfer
/// Multiple selection: add/remove members, calls, admins, etc.
class GroupChatMemberListView: BaseView {
    enum ViewType {
        case remove
        case mention
        case groupCall
        case transfer
        case groupAdmin
    }

    weak var delegate: GroupChatMemberListViewDelegate?

    let groupId: String
    let viewType: ViewType
    init(groupId: String, viewType: ViewType) {
        self.groupId = groupId
        self.viewType = viewType
        super.init(frame: .zero)
        refreshMemberList()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        sendSubviewToBack(searchBackView)
        searchBackView.width = width
    }

    public func changeMemberState(pubkey: String, isSelected: Bool) {
        for model in memberData where model.pubkey == pubkey {
            model.state = isSelected ? .select : .unselect
        }
        tableView.reloadData()
    }

    // MARK: - Data

    private(set) var selfMemberEntity: GroupMemberEntity?
    private(set) var memberPubkeyList: [String] = []
    private(set) var memberData: [ChatMemberModel] = []
    private func refreshMemberList() {
        DispatchQueue.global(qos: .default).async { [weak self] in
            guard let self = self else { return }
            selfMemberEntity = GroupMemberOpr.shared.findSelf(groupId: groupId)
            // Distinguish scenarios
            var memberEntityList = [GroupMemberEntity]()
            switch self.viewType {
            case .remove:
                switch selfMemberEntity?.role {
                case .admin:
                    // Admin: all regular members
                    memberEntityList = GroupMemberOpr.shared.findMembers(id: groupId)
                case .owner:
                    // Owner: all group users (except self)
                    memberEntityList = GroupMemberOpr.shared.find(id: groupId, includeSelf: false)
                default:
                    break
                }
            case .mention:
                // All group users (except self)
                memberEntityList = GroupMemberOpr.shared.find(id: groupId, includeSelf: false)
            case .groupCall:
                // All group users
                memberEntityList = GroupMemberOpr.shared.find(id: groupId)
            case .transfer:
                // All group users (except self)
                memberEntityList = GroupMemberOpr.shared.find(id: groupId, includeSelf: false)
            case .groupAdmin:
                // All group users (except self)
                memberEntityList = GroupMemberOpr.shared.find(id: groupId, includeSelf: false)
            }

            var _memberPubkeyList: [String] = []
            var _memberData: [ChatMemberModel] = []
            memberEntityList.forEach { entity in
                _memberPubkeyList.append(entity.pubkey)
                let model = GroupChatMemberModel(
                    pubkey: entity.pubkey,
                    groupId: self.groupId,
                    role: entity.role
                )
                if let state = self.delegate?.getMemberModelState(pubkey: entity.pubkey) {
                    model.state = state
                }
                _memberData.append(model)
            }
            self.memberPubkeyList = _memberPubkeyList
            self.memberData = _memberData
            DispatchQueue.asyncMain { [weak self] in
                guard let self else { return }
                self.tableView.reloadData()
                self.refreshEmptyView()
            }
        }
    }

    private func refreshEmptyView() {
        let hasMemberRows = !memberData.isEmpty
        let hasMentionAllRow = fixedCellTypes.contains(.mentionAll)
        guard !hasMemberRows && !hasMentionAllRow else {
            removeEmptyView()
            return
        }
        addEmptyView(emptyImage: .defaultData, emptyText: emptyText.localized)
    }

    private var emptyText: String {
        switch viewType {
        case .remove:
            return "empty_list_no_removable_members"
        case .mention, .groupCall, .transfer, .groupAdmin:
            return "empty_list_no_selectable_members"
        }
    }

    // MARK: - UI

    override func setupSubviews() {
        addSubview(tableView)
        tableView.addSubview(searchBackView)
    }

    override func buildConstraints() {
        tableView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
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

    lazy var searchBackView: UIView = {
        let view = UIView()
        view.backgroundColor = .bgColorPage
        return view
    }()
}
