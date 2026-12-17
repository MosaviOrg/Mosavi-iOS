//
//  ChatMessageGroupViewController+Observer.swift
//  MOSS
//

import MossClientDB
import MossKit

extension ChatMessageGroupViewController {

    func addObservers() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(groupDidUpdated(_:)),
            name: .GroupMetadataEntityDidUpserted,
            object: nil)
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(groupMemberDidUpdated(_:)),
            name: .GroupMemberDidUpserted,
            object: nil)
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(groupCallDidUpdated(_:)),
            name: .GroupCallDidUpdated,
            object: nil)
    }

    @objc private func groupCallDidUpdated(_ notification: Notification) {
        DispatchQueue.asyncMain { [weak self] in
            self?.topView.reloadCellData()
        }
    }

    @objc private func groupDidUpdated(_ notification: Notification) {
        guard let id = notification.object as? String, id == groupId else {
            return
        }
        DispatchQueue.asyncMain { [weak self] in
            self?.refreshUI()
        }
    }

    @objc private func groupMemberDidUpdated(_ notification: Notification) {
        guard let id = notification.object as? String, id == groupId else {
            return
        }
        let memberUpdateList = notification.userInfo?[GroupMemberOpr.MemberUpdateKey]
        if let pubkeyList = memberUpdateList as? [String] {
            self.manager?.reloadMemberUser(pubkeyList: pubkeyList)
        }

        DispatchQueue.asyncMain { [weak self] in
            self?.refreshUI()
        }
    }

    override func chatDidUpserted(_ notification: Notification) {
        guard let id = notification.object as? String, id == groupId else {
            return
        }
        DispatchQueue.asyncMain { [weak self] in
            self?.refreshUI()
        }
    }
}
