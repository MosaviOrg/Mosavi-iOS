//
//  ChatMessageChannelViewController+Observer.swift
//  MOSS
//

import MossClientDB
import MossKit

extension ChatMessageChannelViewController {

    func addObservers() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(channelDidUpdated(_:)),
            name: .ChannelMetadataEntityDidUpserted,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(channelMemberDidUpdated(_:)),
            name: .ChannelMemberDidUpserted,
            object: nil
        )
    }

    @objc private func channelDidUpdated(_ notification: Notification) {
        guard let id = notification.object as? String, id == channelId else {
            return
        }
        DispatchQueue.asyncMain { [weak self] in
            self?.refreshUI()
        }
    }

    @objc private func channelMemberDidUpdated(_ notification: Notification) {
        guard let id = notification.object as? String, id == channelId else {
            return
        }
        let memberUpdateList = notification.userInfo?[ChannelMemberOpr.MemberUpdateKey]
        if let pubkeyList = memberUpdateList as? [String] {
            manager?.reloadMemberUser(pubkeyList: pubkeyList)
        }

        DispatchQueue.asyncMain { [weak self] in
            self?.refreshUI()
        }
    }

    override func chatDidUpserted(_ notification: Notification) {
        guard let id = notification.object as? String, id == channelId else {
            return
        }
        DispatchQueue.asyncMain { [weak self] in
            self?.refreshUI()
        }
    }
}
