//
//  MessageChannelCard.swift
//  MOSS
//

import MossClientNet
import Foundation

struct MessageChannelCard: Codable {
    var name: String?
    var picture: String?
    var channelId: String

    init(
        name: String? = nil,
        picture: String? = nil,
        channelId: String
    ) {
        self.name = name
        self.picture = picture
        self.channelId = channelId
    }

    var pictureURL: URL? {
        guard let picture = picture?.trimmed, !picture.isEmpty else {
            return nil
        }
        return URL(string: picture)
    }

    func descText(userName _: String) -> String {
        return "message_tag_channel_card_desc".localized
    }
}
