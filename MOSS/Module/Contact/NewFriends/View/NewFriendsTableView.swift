//
//  NewFriendsTableView.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import UIKit

class NewFriendsTableView: UITableView {

    convenience init() {
        self.init(frame: .zero, style: .plain)
    }
    
    override init(frame: CGRect, style: UITableView.Style) {
        super.init(frame: frame, style: style)
        backgroundColor = .bgColorContainer
        setupTableView()
        refreshApplyList()
        addObserver()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        sendSubviewToBack(searchBackView)
        searchBackView.width = width
    }
    
    private func addObserver() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(contactRelationShipDidUpserted(notification:)),
            name: .ContactRelationShipDidUpserted,
            object: nil)
    }
    
    @objc private func contactRelationShipDidUpserted(notification: Notification) {
        refreshApplyList()
    }
    
    // MARK: Data
    var recentApplies: [ContactApplyEntity] = []
    var olderApplies: [ContactApplyEntity] = []
    private func refreshApplyList() {
        DispatchQueue.global(qos: .default).async { [self] in
            var _olderApplies: [ContactApplyEntity] = []
            var _recentApplies: [ContactApplyEntity] = []
            let list = ContactRelationshipOpr.shared.applyList()
            list.forEach { entity in
                if entity.createdExpired {
                    _olderApplies.append(entity)
                } else {
                    _recentApplies.append(entity)
                }
            }
            DispatchQueue.asyncMain { [weak self] in
                guard let self else { return }
                recentApplies = _recentApplies
                olderApplies = _olderApplies
                reloadData()
                updateNewFriendEnterTime()
                setupEmptyView()
            }
        }
    }

    private func updateNewFriendEnterTime() {
        var firstApply = self.recentApplies.first
        if firstApply == nil {
            firstApply = self.olderApplies.first
        }
        guard let firstApply else {
            try? SettingsOpr.shared.upsert(name: .lastNewFriendEnterTime, value: Date().currentTimestamp)
            return
        }
        try? SettingsOpr.shared.upsert(name: .lastNewFriendEnterTime, value: firstApply.createdAt)
    }

    private func setupEmptyView() {
        if (recentApplies.count + olderApplies.count) <= 0 {
            self.addEmptyView(emptyImage: .defaultData, emptyText: "empty_list_friend_request".localized)
        } else {
            self.removeEmptyView()
        }
    }

    var tabBarType: NewFriendsTabBarType = .selfApp {
        didSet {
//            reloadData()
        }
    }

    var fixedCellTypes: [NewFriendsCellType] {
        return [.search, .tabbar]
    }

    // MARK: UI
    private func setupTableView() {
        separatorStyle = .none
        delegate = self
        dataSource = self
        sectionHeaderTopPadding = 0
        setupBackView()
        registerCell()
    }
    
    private var searchBackView = UIView()
    private func setupBackView() {
        searchBackView.backgroundColor = .bgColorPage
        addSubview(searchBackView)
    }
    
    private func registerCell() {
        NewFriendsCellType.allCases.forEach { type in
            register(type.cellClass, forCellReuseIdentifier: type.cellIdentifier)
        }
        NewFriendsHeaderType.allCases.forEach { type in
            register(type.headerClass, forHeaderFooterViewReuseIdentifier: type.headerIdentifier)
        }
    }
}

extension NewFriendsTableView: UITableViewDelegate, UITableViewDataSource {
    
    private func sectionHeaderType(section: Int) -> NewFriendsHeaderType? {
        if section == 0 {
            return nil
        }
        if numberOfSections == 3 {
            if section == 1 {
                // section=1: whin three days
                return .recent
            } else if section == 2 {
                // section=2: older three days
                return .ago
            }
        } else if numberOfSections == 2 {
            if recentApplies.count > 0 {
                return .recent
            } else if olderApplies.count > 0 {
                return .ago
            }
        }
        return nil
    }
    
    /// There are three section cases
    /// - 1. Only data older than three days, section=2
    /// - 2. Only data within the last three days, section=2
    /// - 3. Both older and recent data, section=3
    func numberOfSections(in tableView: UITableView) -> Int {
        var sections = 1
        if recentApplies.count > 0 {
            sections += 1
        }
        if olderApplies.count > 0 {
            sections += 1
        }
        return sections
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        guard let type = sectionHeaderType(section: section) else {
            return 0
        }
        return type.headerHeight
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        guard let type = sectionHeaderType(section: section) else {
            return nil
        }
        guard let header = tableView.dequeueReusableHeaderFooterView(withIdentifier: NewFriendsTimeHeaderView.headerIdentifier) as? NewFriendsTimeHeaderView else {
            return nil
        }
        header.headerType = type
        return header
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        guard let type = sectionHeaderType(section: section) else {
            return fixedCellTypes.count
        }
        if type == .recent {
            return recentApplies.count
        } else if type == .ago {
            return olderApplies.count
        }
        return 0
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        guard let sectionType = sectionHeaderType(section: indexPath.section) else {
            let cellType = fixedCellTypes[indexPath.row]
            return cellType.cellHeight
        }
        return sectionType.cellHeight
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let sectionType = sectionHeaderType(section: indexPath.section) else {
            let cellType = fixedCellTypes[indexPath.row]
            let cell = tableView.dequeueReusableCell(withIdentifier: cellType.cellIdentifier, for: indexPath)
            if let tabBarCell = cell as? NewFriendsTabBarCell {
                tabBarCell.tabBarTypeDidChanged = { [weak self] newType in
                    self?.tabBarType = newType
                }
            }
            return cell
        }
        let cell = tableView.dequeueReusableCell(withIdentifier: sectionType.cellIdentifier, for: indexPath)
        if let userCell = cell as? NewFriendsUserCell {
            if sectionType == .recent {
                userCell.applyEntity = recentApplies[indexPath.row]
                userCell.isLastUser = indexPath.row == recentApplies.count - 1
            } else if sectionType == .ago {
                userCell.applyEntity = olderApplies[indexPath.row]
                userCell.isLastUser = indexPath.row == olderApplies.count - 1
            }
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        guard let sectionType = sectionHeaderType(section: indexPath.section) else {
            return
        }
        if sectionType == .recent {
            let applyEntity = recentApplies[indexPath.row]
            enterUserProfilePage(applyEntity: applyEntity)
        } else if sectionType == .ago {
            let applyEntity = olderApplies[indexPath.row]
            enterUserProfilePage(applyEntity: applyEntity)
        }
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let offsetY = scrollView.contentOffset.y
        if offsetY < 0 {
            searchBackView.top = offsetY
            searchBackView.height = abs(offsetY)
        }
    }
}
