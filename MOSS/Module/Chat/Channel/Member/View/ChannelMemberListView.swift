//
//  ChannelMemberListView.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit
import MJRefresh

enum ChannelMemberListViewMode {
    case browse
    case mention(allowsMentionAll: Bool)
    case select(layoutStyle: ChatMemberListUserCell.LayoutStyle)

    var showsMentionAllCell: Bool {
        switch self {
        case .mention(let allowsMentionAll):
            return allowsMentionAll
        case .browse, .select:
            return false
        }
    }

    var userLayoutStyle: ChatMemberListUserCell.LayoutStyle {
        switch self {
        case .browse, .mention:
            return .readonly
        case .select(let layoutStyle):
            return layoutStyle
        }
    }
}

protocol ChannelMemberListViewDelegate: AnyObject {
    /// Tap a member
    func memberListView(_ view: ChannelMemberListView, didSelect member: ChannelMemberListModel)
    /// Tap @all
    func memberListViewDidSelectMentionAll(_ view: ChannelMemberListView)
    /// Scrolled to the bottom, trigger load more
    func memberListViewDidReachBottom(_ view: ChannelMemberListView)
    /// Return the member's current selection state (reused by selection scenarios)
    func memberListView(_ view: ChannelMemberListView, stateFor member: ChannelMemberListModel) -> ChatMemberModel.State
}

extension ChannelMemberListViewDelegate {
    func memberListViewDidSelectMentionAll(_ view: ChannelMemberListView) {}
    func memberListViewDidReachBottom(_ view: ChannelMemberListView) {}

    func memberListView(_ view: ChannelMemberListView, stateFor member: ChannelMemberListModel) -> ChatMemberModel.State {
        return .unselect
    }
}

final class ChannelMemberListView: BaseView {

    weak var delegate: ChannelMemberListViewDelegate?

    /// List interaction mode:
    /// - browse: plain browsing
    /// - mention: @member, may show @all depending on permission
    /// - select: selection type (switch between selectable/removable via layoutStyle)
    var mode: ChannelMemberListViewMode = .browse {
        didSet {
            tableView.reloadData()
        }
    }

    /// Whether to show the regular member group title; defaults to the existing member list style.
    var showsSectionHeaders: Bool = true {
        didSet {
            tableView.reloadData()
        }
    }

    /// Grouped member data (owner/admins/members)
    private(set) var sections: [ChannelMemberListSection] = []

    // MARK: - Public API

    func updateSections(_ sections: [ChannelMemberListSection]) {
        self.sections = sections
        tableView.reloadData()
    }

    /// Enable or disable footer load more
    func enableFooterLoadMore(_ enable: Bool) {
        if enable {
            tableView.mj_footer = loadFooter
        } else {
            tableView.mj_footer?.endRefreshing()
            tableView.mj_footer = nil
        }
    }

    /// End footer load more and decide the next state by hasMore
    func endFooterLoadMore(hasMore: Bool) {
        tableView.mj_footer?.endRefreshing()
        if hasMore {
            tableView.mj_footer?.resetNoMoreData()
            if tableView.mj_footer == nil {
                tableView.mj_footer = loadFooter
            }
        } else {
            tableView.mj_footer?.endRefreshingWithNoMoreData()
            tableView.mj_footer = nil
        }
    }

    /// Refresh after external member state changes (e.g. multi-select checked state)
    func refreshSelectionState() {
        tableView.reloadData()
    }

    // MARK: - UI

    override func setupSubviews() {
        addSubview(tableView)
    }

    override func buildConstraints() {
        tableView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    /// Main list view: member groups + mentionAll entry on top
    fileprivate lazy var tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .plain)
        tableView.backgroundColor = .bgColorContainer
        tableView.separatorStyle = .none
        tableView.sectionHeaderTopPadding = 0.0
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(ChatMemberListUserCell.self, forCellReuseIdentifier: ChatMemberListUserCell.cellIdentifier)
        tableView.register(ChatMemberListMentionAllCell.self, forCellReuseIdentifier: ChatMemberListMentionAllCell.cellIdentifier)
        tableView.register(ChannelMemberListSectionHeader.self, forHeaderFooterViewReuseIdentifier: ChannelMemberListSectionHeader.headerIdentifier)
        return tableView
    }()

    fileprivate lazy var loadFooter: MJRefreshAutoNormalFooter = {
        let footer = MJRefreshAutoNormalFooter(
            refreshingTarget: self,
            refreshingAction: #selector(beginFooterLoadMore)
        )
        footer.setTitle("", for: .idle)
        footer.setTitle("", for: .refreshing)
        footer.setTitle("", for: .noMoreData)
        footer.stateLabel?.isHidden = true
        footer.labelLeftInset = 0
        return footer
    }()

    @objc
    private func beginFooterLoadMore() {
        delegate?.memberListViewDidReachBottom(self)
    }
}
