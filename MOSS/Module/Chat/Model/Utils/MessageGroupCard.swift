//
//  MessageGroupCard.swift
//  MOSS
//

import MossClientNet

struct MessageGroupCard: Codable {
    var name: String?
    var picture: URL?
    var groupId: String
    var createdAt: Int64
    var sharedPubkey: String?   // Inviter pubkey
    var sig: String?
    /// Group version number
    var version: String?

    func descText(userName: String) -> String {
        var descText = "\"\(userName)\"" + " "
        descText += "group_invitation_sender".localized + " "
        descText += "\"\(self.name ?? "")\"" + ", "
        descText += "group_invitation_prompt_action".localized
        return descText
    }
}
