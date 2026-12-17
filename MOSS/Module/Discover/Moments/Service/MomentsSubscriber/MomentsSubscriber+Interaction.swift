//
//  MomentsSubscriber+Interaction.swift
//  MOSS
//

import MossClientDB

extension MomentsSubscriber {
    // MARK: - Interaction Data

    /// Initializes data
    func initInteractionData() {
        let lastReadAt: Int64? = SettingsOpr.shared.findByName(name: .lastReadAtOfMomentsInteraction)

        let (count, lastEntity) = momentsInteractionOpr.countUnread(lastReadAt: lastReadAt ?? 0)
        if count > 0, let lastEntity {
            interactionData = InteractionData(
                lastActionPubkey: lastEntity.authorPubkey,
                count: count
            )
        } else {
            interactionData = nil
        }
    }

    /// Resets interaction data; called after the user views interactions
    func resetInteractionData() {
        queue.async { [weak self] in
            MMILog("MomentsSubscriber interactionData before reset: \(String(describing: self?.interactionData))")
            self?.interactionData = nil
            NotificationCenter.default.post(name: .momentsInteractionDidUpdate, object: nil)
        }
    }

    /// Adds interaction data
    internal func increaseInteractionData(postID: String, likes: MomentsPostLike) {
        guard likes.isSelfInvolved == true else {
            return  // Like not related to me; ignore
        }
        if likes.authorPubkey == myPubkey {
            return  // Ignore my own interactions
        }
        if momentsInteractionOpr.exist(id: likes.likeId) {
            return  // Like already exists; ignore
        }

        var count = interactionData?.count ?? 0
        count += 1
        self.interactionData = InteractionData(
            lastActionPubkey: likes.authorPubkey,
            count: count
        )
        MMDLog("Add interaction data: \(String(describing: likes))")
        NotificationCenter.default.post(name: .momentsInteractionDidUpdate, object: interactionData)
    }

    /// Adds interaction data
    internal func increaseInteractionData(postID: String, reply: MomentsPostReply) {
        guard reply.isSelfInvolved == true else {
            return  // Reply not related to me; ignore
        }
        // Ignore my own interactions
        if reply.authorPubkey == myPubkey {
            return
        }
        if momentsInteractionOpr.exist(id: reply.replyId) {
            return  // Reply already exists; ignore
        }

        var count = interactionData?.count ?? 0
        count += 1
        self.interactionData = InteractionData(
            lastActionPubkey: reply.authorPubkey,
            count: count
        )
        MMDLog("Add interaction data: \(String(describing: reply))")
        NotificationCenter.default.post(name: .momentsInteractionDidUpdate, object: interactionData)
    }
}
