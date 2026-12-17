//
//  ChannelMentionListViewController.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import MossKit
import MossNostrKit

final class ChannelMentionListViewController: BaseChannelMemberListViewController {
    struct Member {
        let pubkey: String
        let name: String
    }

    struct Configuration {
        let channelId: String
        let completion: ((Bool, [Member]) -> Void)?
    }

    let config: Configuration
    init(config: Configuration) {
        self.config = config
        super.init(channelId: config.channelId)
        selectedFilterType = .nonHidden
    }

    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = "group_select_mention_title".localized
        memberListView.mode = .mention(allowsMentionAll: canMentionAll)
        navigationItem.leftBarButtonItem = .init(
            image: .closeBlack24,
            style: .plain,
            target: self,
            action: #selector(closeButtonAction)
        )
    }

    override func didSelectMember(pubkey: String) {
        let member = loadedMembers.first { $0.pubkey == pubkey }
        closePage()

        let memberName: String
        if let alias = member?.alias?.trimmed, !alias.isEmpty {
            memberName = alias
        } else if let name = member?.name?.trimmed, !name.isEmpty {
            memberName = name
        } else {
            memberName = NostrUtils.shortenPubkey(pubkey)
        }
        let mentionMember = Member(pubkey: pubkey, name: memberName)
        config.completion?(false, [mentionMember])
    }

    override func didSelectMentionAll() {
        guard canMentionAll else {
            return
        }
        closePage()
        config.completion?(true, [])
    }

    override var searchMode: ChatMemberSearchView.Mode {
        return .channelNonHidden
    }

    override func membersForDisplay(from members: [ChannelMemberListModel]) -> [ChannelMemberListModel] {
        guard let selfPubkey = AccountServiceInstance()?.loginPubkey else {
            return members
        }
        return members.filter { $0.pubkey != selfPubkey }
    }

    override func rebuildSections() {
        super.rebuildSections()
        refreshEmptyView()
    }

    private var canMentionAll: Bool {
        guard let role = ChannelMemberOpr.shared.findSelf(channelId: channelId)?.role else {
            return false
        }
        switch role {
        case .owner, .admin:
            return true
        case .member:
            return false
        }
    }

    private func refreshEmptyView() {
        guard !canMentionAll, displaySections.isEmpty else {
            memberListView.removeEmptyView()
            return
        }
        memberListView.addEmptyView(emptyImage: .defaultData, emptyText: "empty_list_no_selectable_members".localized)
    }

    @objc
    private func closeButtonAction() {
        closePage()
        config.completion?(false, [])
    }

    private func closePage() {
        if navigationController?.presentingViewController != nil {
            navigationController?.dismiss(animated: true)
        } else {
            navigationController?.popViewController(animated: true)
        }
    }
}
