//
//  TeamService.swift
//  MOSS
//

import MossClientNet

import MossClientDB
import Foundation
import MossNostrKit

/// Team account related operations
class TeamService {
    private let keyPair: KeyPair
    private let apiService: MossApiService
    private var serverMetadataOpr: ServerMetadataOpr {
        ServerMetadataOpr.shared
    }
    private var chatOpr: ChatOpr {
        ChatOpr.shared
    }

    init(keyPair: KeyPair) {
        self.keyPair = keyPair
        self.apiService = MossApiService(keyPair: keyPair)
    }

    /// Fetches team info and stores it in the database
    func updateTeamInfo() async throws -> [ServerMetadataEntity] {
        let data = try await apiService.getTeamInfo()
        let id = data.sessionId
        let type = data.type
        let createdAt = data.createdAt
        let updatedAt = data.updatedAt
        let entities = data.info.map {
            ServerMetadataEntity(
                id: id,
                lang: $0.lang,
                name: $0.name,
                type: type,
                avatarURL: $0.avatarURL,
                desc: $0.desc,
                nameColor: $0.nameColor,
                createdAt: createdAt,
                updatedAt: updatedAt
            )
        }
        try serverMetadataOpr.upsert(data: entities)
        return entities
    }

    /// Inserts the team account info into the chat list
    func insertIntoChat(teamEntity: ServerMetadataEntity) throws {
        // Do not insert if it already exists
        let isExist = chatOpr.exist(id: teamEntity.id)
        if isExist {
            return
        }

        let now = Int64(Date().currentTimestamp)
        let extAttr = ChatExtAttr(
            // lastReadedAt is the current time on first add
            lastReadedAt: now,
            type: ChatType.team.rawValue
        )
        try chatOpr.insert(
            id: teamEntity.id,
            attr: extAttr,
            createdAt: teamEntity.createdAt ?? now
        )
    }

    /// Fetches service info
    /// - Parameters:
    ///   - order: desc or asc
    func getSessionMessages(id: String, since: Int? = nil, limit: Int = 20, order: ApiServiceOrder = .desc) async throws -> [MessageEntity] {
        let data = try await apiService.getSessionMessages(sessionId: id, since: since, limit: limit, order: order)
        let chatId = data.sessionId
        let entities = data.messages.compactMap {
            let item = Self.convertToMessageEntity(chatId: chatId, data: $0)
            return item
        }
        return entities
    }

    static func convertToMessageEntity(chatId: String, data: SessionMessage) -> MessageEntity? {
        let item = MessageEntity(
            id: String(data.seq),
            pubkey: chatId,
            kind: .teamMessage,
            content: data.event.content,
            createdAt: data.event.createdAt,
            plaintext: data.event.content,
            chatId: chatId,
            type: data.event.messageType
        )
        if let deletedAt = data.deletedAt {
            item.deletedAt = deletedAt
        }
        return item
    }
}
