//
//  ChatAdminListMemberView.swift
//  MOSS
//

import MossClientUI
import Foundation
import SnapKit
import MossKit

struct ChatAdminListMemberInfo {
    let pubkey: String
    let name: String
    let avatarUrl: URL?
}

enum ChatAdminListManagementState: Equatable {
    /// The current user cannot manage the admin list; the add entry and remove buttons are hidden
    case readOnly
    /// The current user can add and remove admins
    case editable
    /// The current user can remove admins, but the admin limit is reached so no more can be added
    case addLimitReached(maxCount: Int)
}

protocol ChatAdminListMemberDataSource: AnyObject {
    /// Management state of the admin list for the current user
    var adminManagementState: ChatAdminListManagementState { get }
    /// Admins currently displayed
    var adminMemberInfos: [ChatAdminListMemberInfo] { get }
}

protocol ChatAdminListMemberViewDelegate: AnyObject {
    func groupAdminListMemberViewDidSelectAdd(_ memberView: ChatAdminListMemberView)
    func groupAdminListMemberView(
        _ memberView: ChatAdminListMemberView,
        didSelectRemove adminInfo: ChatAdminListMemberInfo
    )
}

class ChatAdminListMemberView: BaseView {

    weak var delegate: ChatAdminListMemberViewDelegate?

    let dataSource: ChatAdminListMemberDataSource
    init(dataSource: ChatAdminListMemberDataSource) {
        self.dataSource = dataSource
        super.init(frame: .zero)
    }

    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func reloadData() {
        tableView.reloadData()
        setNeedsLayout()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        updateScrollEnabledIfNeeded()
    }

    override func setupSubviews() {
        addSubview(tableView)
    }

    override func buildConstraints() {
        tableView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    private func updateScrollEnabledIfNeeded() {
        tableView.layoutIfNeeded()
        let visibleHeight = tableView.bounds.height - tableView.adjustedContentInset.top - tableView.adjustedContentInset.bottom
        guard visibleHeight > 0 else {
            tableView.isScrollEnabled = true
            return
        }

        // Disable scrolling when the height fits the visible area; enable it otherwise
        tableView.isScrollEnabled = tableView.contentSize.height > (visibleHeight + 0.5)
    }

    lazy var tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .plain)
        tableView.backgroundColor = .clear
        tableView.delegate = self
        tableView.dataSource = self
        tableView.separatorStyle = .none
        tableView.alwaysBounceVertical = true
        tableView.contentInset = .init(top: 0, left: 0, bottom: 48, right: 0)
        tableView.scrollIndicatorInsets = .init(top: 0, left: 0, bottom: 48, right: -3)
        ChatAdminListMemberCellType.allCases.forEach { type in
            tableView.register(type.cellClass, forCellReuseIdentifier: type.cellIdentifier)
        }
        return tableView
    }()

}

extension ChatAdminListMemberView: UITableViewDelegate, UITableViewDataSource {
    var cellTypes: [ChatAdminListMemberCellType] {
        var types: [ChatAdminListMemberCellType] = []
        let adminCount = dataSource.adminMemberInfos.count
        if dataSource.adminManagementState != .readOnly {
            types.append(.add)
        }
        types.append(contentsOf: Array(repeating: .member, count: adminCount))
        return types
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return cellTypes.count
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let cellType = cellTypes[indexPath.row]
        return cellType.cellHeight
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cellType = cellTypes[indexPath.row]
        let cell = tableView.dequeueReusableCell(withIdentifier: cellType.cellIdentifier, for: indexPath)
        if let addCell = cell as? ChatAdminListAddCell {
            addCell.state = dataSource.adminManagementState
            addCell.showsTopSeparatorLine = indexPath.row == 0
        }
        if let memberCell = cell as? ChatAdminListMemberCell {
            guard let adminInfo = adminInfo(at: indexPath) else {
                return cell
            }
            memberCell.adminInfo = adminInfo
            // Only the owner can remove admins
            memberCell.showRemove = dataSource.adminManagementState != .readOnly
            memberCell.showsTopSeparatorLine = indexPath.row == 0
            memberCell.removeButtonActionBlock = { [weak self] info in
                guard let self else { return }
                guard let info else { return }
                delegate?.groupAdminListMemberView(self, didSelectRemove: info)
            }
        }
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let cellType = cellTypes[indexPath.row]
        switch cellType {
        case .add:
            guard dataSource.adminManagementState == .editable else {
                return
            }
            delegate?.groupAdminListMemberViewDidSelectAdd(self)
        default:
            break
        }
    }

    private func adminInfo(at indexPath: IndexPath) -> ChatAdminListMemberInfo? {
        let addCellOffset = dataSource.adminManagementState != .readOnly ? 1 : 0
        let adminIndex = indexPath.row - addCellOffset
        guard adminIndex >= 0, adminIndex < dataSource.adminMemberInfos.count else {
            return nil
        }
        return dataSource.adminMemberInfos[adminIndex]
    }
}
