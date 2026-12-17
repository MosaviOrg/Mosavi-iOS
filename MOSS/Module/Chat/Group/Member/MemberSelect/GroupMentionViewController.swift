//
//  GroupMentionViewController.swift
//  MOSS
//

import MossClientUI
import Foundation
import SnapKit
import MossKit
import MossNostrKit

class GroupMentionViewController: GroupMemberSelectViewController {

    struct Configuration {
        // swiftlint:disable:next nesting
        struct Member {
            let pubkey: String
            let name: String
        }

        let groupId: String
        let completion: ((Bool, [Member]) -> Void)?
    }

    let config: Configuration
    init(config: Configuration) {
        self.config = config
        super.init(groupId: config.groupId)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = "group_member_list_title".localized
    }

    override func closeButtonAction() {
        super.closeButtonAction()
        config.completion?(false, [])
    }

    override func didSelectMember(model: ChatMemberModel) {
        super.didSelectMember(model: model)
        navigationController?.dismiss(animated: true)
        // The returned userName should only contain the group nickname and the original name
        let userName = (model.memberAliasName ?? model.name) ?? NostrUtils.shortenPubkey(model.pubkey)
        let member = Configuration.Member(pubkey: model.pubkey, name: userName)
        config.completion?(false, [member])
    }

    override func didSelectMentionAll() {
        super.didSelectMentionAll()
        navigationController?.dismiss(animated: true)
        config.completion?(true, [])
    }
}
