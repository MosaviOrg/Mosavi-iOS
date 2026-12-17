//
//  ChannelBlockListViewController.swift
//  MOSS
//

import MossClientUI
import SnapKit

/// Channel blacklist list page.
/// Shows blacklisted members and provides bottom entries for blacklisting and removing from the blacklist.
final class ChannelBlockListViewController: BaseChannelMemberListViewController {
    init(channelId: String) {
        super.init(channelId: channelId, dataProvider: ChannelBlockListDataProvider(channelId: channelId))
    }

    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        updateNavigationTitle()
        refreshEmptyView()
    }

    override func setupSubviews() {
        super.setupSubviews()
        memberListView.showsSectionHeaders = false
        view.addSubview(bottomActionView)
    }

    override func buildConstaints() {
        super.buildConstaints()
        bottomActionView.snp.makeConstraints { make in
            make.left.right.bottom.equalToSuperview()
            make.height.equalTo(ChannelBlockListBottomActionView.height)
        }
    }

    override var searchMode: ChatMemberSearchView.Mode {
        return .channelBlockList
    }

    override var memberListBottomAnchorItem: ConstraintItem {
        return bottomActionView.snp.top
    }

    override func rebuildSections() {
        super.rebuildSections()
        refreshEmptyView()
    }

    private func refreshEmptyView() {
        let hasData = !displaySections.isEmpty
        updateNavigationTitle()
        bottomActionView.update(hasData: hasData)

        if hasData {
            memberListView.removeEmptyView()
        } else {
            memberListView.addEmptyView(emptyImage: .defaultData, emptyText: "channel_profile_manage_ban_list_empty_text".localized)
        }
    }

    /// Show the count when the blacklist has data, consistent with the design title.
    private func updateNavigationTitle() {
        let title = "channel_profile_manage_ban_list_page_title".localized
        guard !loadedMembers.isEmpty else {
            navigationItem.title = title
            return
        }
        navigationItem.title = String(format: "universal_title_count_format".localized, title, String(loadedMembers.count))
    }

    /// Open the blacklist member multi-select page and reload the current list after removal succeeds.
    private func enterRemoveBlockPage() {
        let removeVC = ChannelBlockRemoveViewController(
            channelId: channelId,
            dataProvider: dataProvider,
            removeSuccessAction: { [weak self] in
                self?.reloadData()
            }
        )
        let channelNav = ChatBaseNavigationController(rootViewController: removeVC)
        navigationController?.present(channelNav, animated: true)
    }

    /// Open the channel member multi-select page and reload the current list after blacklisting succeeds.
    private func enterAddBlockPage() {
        let addVC = ChannelBlockAddViewController(
            channelId: channelId,
            blockSuccessAction: { [weak self] in
                self?.reloadData()
            }
        )
        let channelNav = ChatBaseNavigationController(rootViewController: addVC)
        navigationController?.present(channelNav, animated: true)
    }

    private lazy var bottomActionView: ChannelBlockListBottomActionView = {
        let view = ChannelBlockListBottomActionView()
        view.blockAction = { [weak self] in
            self?.enterAddBlockPage()
        }
        view.removeAction = { [weak self] in
            self?.enterRemoveBlockPage()
        }
        return view
    }()
}
