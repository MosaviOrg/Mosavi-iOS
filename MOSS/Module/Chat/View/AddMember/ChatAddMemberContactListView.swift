//
//  ChatAddMemberContactListView.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import Foundation
import OrderedCollections
import SCIndexView
import SnapKit

protocol ChatAddMemberContactListViewDelegate: AnyObject {
    func didSelectedSearch()
    func shouldSelectContact(model: ChatMemberModel) -> Bool
    func didSelectedContact(model: ChatMemberModel)
    func didUnselectedContact(model: ChatMemberModel)
}

extension ChatAddMemberContactListViewDelegate {
    func shouldSelectContact(model: ChatMemberModel) -> Bool {
        return true
    }
}

class ChatAddMemberContactListView: BaseView {

    /// Contact list business mode, which decides the disable rules for candidate contacts in the current scenario.
    enum Mode {
        /// Create group: no existing members; only upstream rules such as preset pubkeys / the current user disable selection.
        case createGroup
        /// Add group members: contacts already in the group are disabled using the local group member table.
        case addGroupMember
        /// Add channel members: the channel member table only caches a subset of members, so the disabled state is controlled by the contact status returned by the contact-status API.
        case addChannelMember

        var chatType: ChatType {
            switch self {
            case .createGroup, .addGroupMember:
                return .group
            case .addChannelMember:
                return .channel
            }
        }
    }

    struct Configuration {
        let mode: Mode
        /// Preset member pubkeys when creating a group from a DM, used to disable selection in the list.
        let fromPubkey: String?
        /// Conversation ID when adding members to a group/channel; nil when creating a group.
        let chatId: String?

        init(
            mode: Mode,
            fromPubkey: String? = nil,
            chatId: String? = nil
        ) {
            self.mode = mode
            self.fromPubkey = fromPubkey
            self.chatId = chatId
        }
    }

    weak var delegate: ChatAddMemberContactListViewDelegate?

    let config: Configuration
    init(config: Configuration) {
        self.config = config
        super.init(frame: .zero)
        refreshList()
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
        defer {
            tableView.reloadData()
        }
        contactsByInitial.forEach { (_, value) in
            for model in value where model.pubkey == pubkey {
                guard !model.isDisabled else { continue }
                model.state = isSelected ? .select : .unselect
            }
        }
        for model in contactsWithoutInitial where model.pubkey == pubkey {
            guard !model.isDisabled else { continue }
            model.state = isSelected ? .select : .unselect
        }
    }

    public func showIndicator(show: Bool) {
        if show {
            configIndicatorData()
        } else {
            removeIndicatorData()
        }
    }

    // MARK: - Data

    private(set) var existingMemberPubkeyList: [String] = []
    private func refreshExistingMemberList() {
        switch config.mode {
        case .createGroup:
            existingMemberPubkeyList = []
        case .addGroupMember:
            guard let chatId = config.chatId else {
                existingMemberPubkeyList = []
                return
            }
            let memberPubkeyList = GroupMemberOpr.shared.find(id: chatId)
            existingMemberPubkeyList = memberPubkeyList.map { $0.pubkey }
        case .addChannelMember:
            // The channel member table only caches partial data (owner/admins/current user), so it cannot represent the full membership.
            // When adding channel members, alreadyMember/isBlocked returned by the contact-status API control the disabled state.
            existingMemberPubkeyList = []
        }
    }

    var contactsByInitial: OrderedDictionary<Character, [ChatMemberModel]> = [:]
    var contactsWithoutInitial: [ChatMemberModel] = []
    /// Contacts additionally disabled and shown as selected (e.g. alreadyMember returned by the contact-status API).
    private var additionalDisabledPubkeys = Set<String>()
    /// Contacts additionally disabled and shown as unselected (e.g. isBlocked returned by the contact-status API).
    private var additionalDisabledUnselectedPubkeys = Set<String>()

    func updateAdditionalMemberStates(
        disabledPubkeys: [String],
        disabledUnselectedPubkeys: [String]
    ) {
        additionalDisabledPubkeys = Set(disabledPubkeys)
        additionalDisabledUnselectedPubkeys = Set(disabledUnselectedPubkeys)
        refreshList()
    }

    private func refreshList() {
        let disabledPubkeysSnapshot = additionalDisabledPubkeys
        let disabledUnselectedPubkeysSnapshot = additionalDisabledUnselectedPubkeys
        DispatchQueue.global(qos: .default).async { [self] in
            var contactsGroupedByInitial: [Character: [ChatMemberModel]] = [:]
            var contactsWithoutInitial: [ChatMemberModel] = []
            self.refreshExistingMemberList()
            let list: [ContactEntity] = ContactOpr.shared.list()
            list.forEach { entity in
                let model = ChatMemberModel(
                    contactEntity: entity,
                    chatId: self.config.chatId,
                    chatType: self.config.mode.chatType
                )
                if model.pubkey == self.config.fromPubkey {
                    model.state = .disable
                }
                if self.existingMemberPubkeyList.contains(model.pubkey) {
                    model.state = .disable
                }
                if disabledPubkeysSnapshot.contains(model.pubkey) {
                    model.state = .disable
                }
                if disabledUnselectedPubkeysSnapshot.contains(model.pubkey) {
                    model.state = .disabledUnselected
                }
                if let firstLatin = entity.nameLatin?.first, firstLatin.isLetter {
                    contactsGroupedByInitial[firstLatin, default: []].append(model)
                } else {
                    contactsWithoutInitial.append(model)
                }
            }
            // sort in every value array
            for (key, var value) in contactsGroupedByInitial {
                value.sort { ($0.contactNameLatin ?? "") < ($1.contactNameLatin ?? "") }
                contactsGroupedByInitial[key] = value
            }

            // sort data key
            var sortedContactsByInitial = OrderedDictionary(uniqueKeysWithValues: contactsGroupedByInitial)
            sortedContactsByInitial.sort { $0.key < $1.key }
            contactsWithoutInitial.sort { ($0.contactNameLatin ?? "") < ($1.contactNameLatin ?? "") }

            DispatchQueue.asyncMain { [weak self] in
                guard let self else { return }
                self.contactsByInitial = sortedContactsByInitial
                self.contactsWithoutInitial = contactsWithoutInitial
                self.configIndicatorData()
                self.tableView.reloadData()
            }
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

extension ChatAddMemberContactListView {
    private func configIndicatorUI() {
        let config = SCIndexViewConfiguration()
        config.indicatorHeight = 40.0
        config.indicatorBackgroundColor = .gray6
        config.indicatorTextFont = .pingFangSemibold(ofSize: .headlineSmall)
        config.indicatorTextColor = .white100
        config.indicatorRightMargin = 30.0

        config.indexItemTextFont = .pingFangRegular(ofSize: .bodyExtraSmall)
        config.indexItemTextColor = .gray6
        config.indexItemSelectedTextFont = .pingFangRegular(ofSize: .bodyExtraSmall)
        config.indexItemSelectedTextColor = .white100
        config.indexItemSelectedBackgroundColor = .brand7
        config.indexItemRightMargin = 8.0
        config.indexItemHeight = 16.0

        tableView.sc_indexViewConfiguration = config
    }

    private func configIndicatorData() {
        var letters = [String]()
        letters.append(UITableView.indexSearch)
        contactsByInitial.keys.forEach { char in
            letters.append(String(char))
        }
        if contactsWithoutInitial.count > 0 {
            letters.append("#")
        }
        tableView.sc_indexViewDataSource = letters
        tableView.sc_startSection = 1
    }

    private func removeIndicatorData() {
        tableView.sc_indexViewDataSource = []
    }
}
