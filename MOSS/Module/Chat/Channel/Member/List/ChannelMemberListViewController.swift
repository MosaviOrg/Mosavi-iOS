//
//  ChannelMemberListViewController.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import MossKit
import SnapKit

/// Channel member list scenario
/// Only this scenario shows the add/remove member buttons in the top-right corner
final class ChannelMemberListViewController: BaseChannelMemberListViewController {

    override var memberListTopAnchorView: UIView {
        return shouldShowFilterTab ? filterTabView : searchEntryView
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupNavigationItems()
        setupFilterTabVisibility()
    }

    func setupNavigationItems() {
        rightActionView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        if shouldShowAddAction {
            rightActionView.addArrangedSubview(addButton)
        }
        if shouldShowRemoveAction {
            rightActionView.addArrangedSubview(removeButton)
        }
        navigationItem.setRightBarButton(UIBarButtonItem(customView: rightActionView), animated: false)
    }

    func setupFilterTabVisibility() {
        filterTabView.isHidden = !shouldShowFilterTab
    }

    var shouldShowRemoveAction: Bool {
        return shouldShowFilterTab
    }

    var shouldShowAddAction: Bool {
        guard let selfMemberEntity = ChannelMemberOpr.shared.findSelf(channelId: channelId) else {
            return false
        }
        return selfMemberEntity.role == .owner || selfMemberEntity.role == .admin || selfMemberEntity.role == .member
    }

    override func setupSubviews() {
        view.addSubview(searchEntryView)
        setupMemberListViews()
        view.addSubview(searchView)
        view.addSubview(searchBar)
        view.addSubview(filterTabView)
    }

    override func buildConstaints() {
        guard let nx_navigationBar else { return }
        searchEntryView.snp.makeConstraints { make in
            make.top.equalTo(nx_navigationBar.snp.bottom)
            make.left.right.equalToSuperview()
            make.height.equalTo(ChatBaseUI.Member.SearchCellHeight)
        }
        filterTabView.snp.makeConstraints { make in
            make.top.equalTo(searchEntryView.snp.bottom)
            make.left.right.equalToSuperview()
        }
        updateMemberListConstraints()
        searchBar.snp.makeConstraints { make in
            make.top.equalTo(nx_navigationBar.snp.bottom)
            make.left.right.equalToSuperview()
            make.height.equalTo(ChatBaseUI.Member.SearchCellHeight)
        }
        searchView.snp.makeConstraints { make in
            make.top.equalTo(searchBar.snp.bottom)
            make.left.right.bottom.equalToSuperview()
        }
    }

    override func remakeMemberListConstraints() {
        updateMemberListConstraints()
    }

    override func didSelectMember(pubkey: String) {
        ContactServiceInstance()?.pushContactProfile(with: pubkey)
    }

    override func reloadData() {
        reloadMemberPageIfNeeded(
            filterType: selectedFilterType,
            applyPage: { [weak self] page, filterType in
                self?.applyLoadedMemberListPage(page, filterType: filterType)
            },
            endFooter: { [weak self] filterType in
                self?.endMemberListFooterLoadMoreIfNeeded(filterType: filterType)
            }
        )
    }

    override func loadMoreIfNeeded() {
        let filterType = selectedFilterType
        loadMoreMemberPageIfNeeded(
            filterType: filterType,
            applyPage: { [weak self] page, filterType in
                self?.applyLoadedMemberListPage(
                    page,
                    filterType: filterType,
                    appending: true
                )
            },
            endFooter: { [weak self] filterType in
                self?.endMemberListFooterLoadMoreIfNeeded(filterType: filterType)
            }
        )
    }

    // MARK: - Action

    @objc func addMemberAction() {
        ChannelService.presentChannelAddMember(channelId: channelId) { [weak self] in
            self?.reloadDataClearingCache()
        }
    }

    @objc func removeMemberAction() {
        ChannelService.presentChannelRemoveMember(channelId: channelId) { [weak self] in
            self?.reloadDataClearingCache()
        }
    }

    // MARK: - Properties

    lazy var shouldShowFilterTab: Bool = {
        guard let role = ChannelMemberOpr.shared.findSelf(channelId: channelId)?.role else {
            return false
        }
        return role == .owner || role == .admin
    }()

    lazy var filterTabView: ChannelMemberFilterTabView = {
        let view = ChannelMemberFilterTabView()
        view.didSelectType = { [weak self] type in
            self?.applyMemberFilter(type: type)
        }
        return view
    }()

    var memberListViewsByFilter: [ChannelMemberFilterType: ChannelMemberListView] = [:]

    lazy var rightActionView: UIStackView = {
        return makeRightNavigationItemView(spacing: 10.0)
    }()

    lazy var addButton: CustomButton = {
        let button = CustomButton()
        button.image = .contactNavigationAdd
        button.hitTestEdgeInsets = .init(top: -8, left: -8, bottom: -8, right: -8)
        button.addTarget(self, action: #selector(addMemberAction), for: .touchUpInside)
        button.sizeToFit()
        return button
    }()

    lazy var removeButton: CustomButton = {
        let button = CustomButton()
        button.image = .channelMemberRemove
        button.hitTestEdgeInsets = .init(top: -8, left: -8, bottom: -8, right: -8)
        button.addTarget(self, action: #selector(removeMemberAction), for: .touchUpInside)
        button.sizeToFit()
        return button
    }()
}
