//
//  ContactTabTableView.swift
//  MOSS
//

import MossClientDB
import UIKit
import SCIndexView
import OrderedCollections

class ContactTabTableView: UITableView {

    var manager: ContactManager?
    convenience init() {
        self.init(frame: .zero, style: .plain)
    }
    
    override init(frame: CGRect, style: UITableView.Style) {
        super.init(frame: frame, style: style)
        backgroundColor = .bgColorPage
        setupTableView()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        sendSubviewToBack(searchBackView)
        searchBackView.width = width
    }

    override func reloadData() {
        super.reloadData()
        configIndicatorData()
    }

    // MARK: Data
    var contactData: OrderedDictionary<Character, [ContactEntity]> {
        return manager?.contactData ?? [:]
    }
    var noLatinData: [ContactEntity] {
        return manager?.noLatinData ?? []
    }
    var fixedCellTypes: [ContactTabCellType] {
        return manager?.fixedCellTypes ?? []
    }
    var newFriendsBadgeCount: Int {
        return ContactServiceInstance()?.newFriendBadgeCount ?? 0
    }
    var groupNotificationBadgeCount: Int {
        return ChatServiceInstance()?.groupNotificationBadgeCount ?? 0
    }
    var channelNotificationBadgeCount: Int {
        return ChatServiceInstance()?.channelNotificationBadgeCount ?? 0
    }

    // MARK: UI
    private func setupTableView() {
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

// MARK: - Indicator
extension ContactTabTableView {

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
}
