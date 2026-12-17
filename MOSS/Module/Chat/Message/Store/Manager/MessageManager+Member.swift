//
//  MessageManager+Member.swift
//  MOSS
//

import MossClientDB
import MossKit

extension MessageManager {
    /// Refreshes the sender display data in the current message list after member info changes.
    /// Triggered by group/channel member update notifications to sync member display info such as nickname and role badge.
    public func reloadMemberUser(pubkeyList: [String]) {
        guard config.chatType == .group || config.chatType == .channel else {
            return
        }
        guard !pubkeyList.isEmpty else {
            return
        }
        queue.async { [weak self] in
            guard let self else { return }
            let _data = data
            let findModels = _data.filter { model in
                let pubkey = model.userModel.pubkey
                return pubkeyList.contains(pubkey)
            }
            findModels.forEach { model in
                if let entity = MessageOpr.shared.find(id: model.messageID) {
                    model.updateWithEntity(entity: entity)
                    model.notifyModelUpdated()
                }
            }
        }
    }

    public func reloadMemberInfoLine() {
        queue.async { [weak self] in
            guard let self else { return }
            let showMemberName = self.showMemberName
            let _data = data

            _data.forEach { model in
                model.showMemberName = showMemberName && model.ownerType == .other
            }
            DispatchQueue.asyncMain { [weak self] in
                guard let self else { return }
                vc?.refreshData()
            }
        }
    }
}
