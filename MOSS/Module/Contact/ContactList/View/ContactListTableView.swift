//
//  ContactListTableView.swift
//  MOSS
//

import MossClientDB
import UIKit
import SCIndexView
import OrderedCollections
import MossKit

class ContactListTableView: UITableView {

    enum ViewType {
        case normal
        case multiSelect

        var userCellType: ContactTabCellType {
            switch self {
            case .normal:
                return .user
            case .multiSelect:
                return .multiUser
            }
        }
    }

    weak var listDelegate: ContactListTableViewDelegate?

    let viewType: ViewType
    init(viewType: ViewType) {
        self.viewType = viewType
        super.init(frame: .zero, style: .plain)
        setupTableView()
        refreshContactList()
        addObserver()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        NotificationCenter.default.removeObserver(self, name: .ContactDidUpserted, object: nil)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        sendSubviewToBack(searchBackView)
        searchBackView.width = width
    }

    public func didSelectContact(pubkey: String) {
        for (_, contacts) in contactData {
            if let index = contacts.firstIndex(where: { $0.pubkey == pubkey }) {
                contacts[index].reverseMultiSelectState()
                reloadData()
                return
            }
        }

        if let index = noLatinData.firstIndex(where: { $0.pubkey == pubkey }) {
            noLatinData[index].reverseMultiSelectState()
            reloadData()
        }
    }

    public func showIndicator(show: Bool) {
        if show {
            configIndicatorData()
        } else {
            removeIndicatorData()
        }
    }

    // MARK: - Observer

    private func addObserver() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(contactDidUpserted(notification:)),
            name: .ContactDidUpserted,
            object: nil)
    }

    @objc private func contactDidUpserted(notification: Notification) {
        refreshContactList()
    }

    // MARK: - Data

    var contactData: OrderedDictionary<Character, [ContactEntity]> = [:]
    var noLatinData: [ContactEntity] = []
    func refreshContactList() {
        DispatchQueue.global(qos: .default).async { [weak self] in
            guard let self else { return }
            var groupedContacts: [Character: [ContactEntity]] = [:]
            var noLatinContacts: [ContactEntity] = []
            let list = ContactOpr.shared.list()
            list.forEach { entity in
                if self.listDelegate?.prepardMultiContactIsSelected(contact: entity) == true {
                    entity.multiSelectState = .select
                }
                if let firstLatin = entity.nameLatin?.first, firstLatin.isLetter {
                    groupedContacts[firstLatin, default: []].append(entity)
                } else {
                    noLatinContacts.append(entity)
                }
            }
            // sort in every value array
            for (key, var value) in groupedContacts {
                value.sort { ($0.nameLatin ?? "") < ($1.nameLatin ?? "") }
                groupedContacts[key] = value
            }

            // sort data key
            var latinContacts = OrderedDictionary(uniqueKeysWithValues: groupedContacts)
            latinContacts.sort { $0.key < $1.key }
            noLatinContacts.sort { ($0.nameLatin ?? "") < ($1.nameLatin ?? "") }

            DispatchQueue.asyncMain { [weak self] in
                guard let self else { return }
                self.contactData = latinContacts
                self.noLatinData = noLatinContacts
                self.configIndicatorData()
                self.reloadData()
            }
        }
    }

    // MARK: - UI

    private func setupTableView() {
        backgroundColor = .bgColorContainer
        contentInsetAdjustmentBehavior = .never
        separatorStyle = .none
        delegate = self
        dataSource = self
        sectionHeaderTopPadding = 0.0
        setupBackView()
        registerCell()
        configIndicatorUI()
    }

    var searchBackView = UIView()
    private func setupBackView() {
        searchBackView.backgroundColor = .bgColorPage
        addSubview(searchBackView)
    }

    private func registerCell() {
        ContactTabCellType.allCases.forEach { type in
            register(type.cellClass, forCellReuseIdentifier: type.cellIdentifier)
        }
        register(ContactTabUserHeader.self, forHeaderFooterViewReuseIdentifier: ContactTabUserHeader.headerIdentifier)
    }
}

extension ContactListTableView {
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

        sc_indexViewConfiguration = config
    }

    private func configIndicatorData() {
        var letters = [String]()
        letters.append(UITableView.indexSearch)
        contactData.keys.forEach { char in
            letters.append(String(char))
        }
        if noLatinData.count > 0 {
            letters.append("#")
        }
        sc_indexViewDataSource = letters
        sc_startSection = 1
    }

    private func removeIndicatorData() {
        sc_indexViewDataSource = []
    }
}
