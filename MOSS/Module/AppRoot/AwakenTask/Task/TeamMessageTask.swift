//
//  TeamMessageTask.swift
//  MOSS
//

import MossClientNet
import MossClientCore

import MossClientDB
import Foundation
import MossNostrKit

extension SettingsEntityName {
    /// Separately records the seq of the last fetched team account message, used for polling team account messages
    /// Not read from the msg table, because messages in the msg table may be missing when inserted via notifications
    static var lastSeqOfFetchedTeamMsg = registerName("lastSeqOfFetchedTeamMsg")
}

/// Task that polls team account messages
class TeamMessageTask: AwakenTaskProtocol {
    private let keyPair: KeyPair
    private let teamService: TeamService
    private var timer: DispatchSourceTimer?

    private var teamEntity: ServerMetadataEntity?

    var serverMetadataOpr: ServerMetadataOpr {
        ServerMetadataOpr.shared
    }
    var msgOpr: MessageOpr {
        MessageOpr.shared
    }

    /// Records the last message of each API response
    /// Comparing the last message of the old and new data tells whether to keep fetching recursively
    var lastItem: MessageEntity?

    let name: AwakenTaskName = .TeamMessageTask

    required init(keyPair: KeyPair) {
        self.keyPair = keyPair
        self.teamService = TeamService(keyPair: keyPair)
    }

    deinit {
        timer?.cancel()
    }

    func runTask() -> Any? {
        startPolling()
        return nil
    }

    private func execTask() async throws {
        /* last seq */
        if let since = getLastSeq() {
            try await fetchMsgWithLastSeq(since)
        } else {
            try await fetchMsgIfFirstTime()
        }
    }

    /// Fetch new messages starting from the last message
    private func fetchMsgWithLastSeq(_ since: Int) async throws {
        guard let teamEntity = getTeamEntity() else {
            return
        }
        let order: ApiServiceOrder = .asc
        let limit = 100
        /* Messages */
        let messageEntities = try await teamService.getSessionMessages(id: teamEntity.id, since: since, limit: limit, order: order)
        MSLogger.info("TeamMessageTask fetchMsgWithLastSeq success, since: \(since), order: \(order), limit: \(limit), count: \(messageEntities.count)")

        if messageEntities.isEmpty {
            return
        }
        msgOpr.insertServerMsg(entities: messageEntities)
        updateLastSeq(messageEntities)

        // Notify
        NotificationCenter.default.post(name: .NewMessageDidReceived, object: messageEntities)
        ChatOpr.shared.showChat(id: teamEntity.id, type: .team)

        if let newLastItem = messageEntities.last, newLastItem.id == lastItem?.id {
            // Duplicate data found; stop recursing
            MSLogger.error("TeamMessageTask fetchMsgWithLastSeq error: duplicate data. since: \(since), limit: \(limit), order: \(order)")
            return
        }
        lastItem = messageEntities.last

        if messageEntities.count < limit {
            return
        }
        /* Recursively fetch all messages */
        try await execTask()
    }

    /// Fetch the latest 20 team account messages on first install or on sign-up/login
    private func fetchMsgIfFirstTime() async throws {
        guard let teamEntity = getTeamEntity() else {
            return
        }
        let order: ApiServiceOrder = .desc
        let limit = 20
        /* Messages */
        let messageEntities = try await teamService.getSessionMessages(id: teamEntity.id, limit: limit, order: order)
        MSLogger.info("TeamMessageTask fetchMsgIfFirstTime success, order: \(order), limit: \(limit), count: \(messageEntities.count)")

        if messageEntities.isEmpty {
            return
        }
        msgOpr.insertServerMsg(entities: messageEntities)
        updateLastSeq(messageEntities)

        // Notify
        NotificationCenter.default.post(name: .NewMessageDidReceived, object: messageEntities)
        ChatOpr.shared.showChat(id: teamEntity.id, type: .team)
    }

    private func startPolling() {
        guard timer == nil else { return }
        let teamMsgPollingFrequency = AppSettings.Chat.teamMsgPollingFrequency * 60  // minutes to seconds

        timer = DispatchSource.makeTimerSource()
        timer?.schedule(deadline: .now(), repeating: Double(teamMsgPollingFrequency))
        timer?.setEventHandler { [weak self] in
            Task {
                do {
                    try await self?.execTask()
                    MSLogger.info("TeamMessageTask schedule success")
                } catch {
                    MSLogger.error("TeamMessageTask schedule error: \(error)")
                }
            }
        }
        timer?.resume()
    }

    private func getTeamEntity() -> ServerMetadataEntity? {
        if teamEntity == nil {
            teamEntity = serverMetadataOpr.findTeam()
        }
        return teamEntity
    }

    /// Get the seq (i.e. message id) of the last message to use as the since parameter
    private func getLastSeq() -> Int? {
        let lastSeqOfFetchedTeamMsg: Int? = SettingsOpr.shared.findByName(name: .lastSeqOfFetchedTeamMsg)
        return lastSeqOfFetchedTeamMsg
    }
    private func updateLastSeq(_ data: [MessageEntity]) {
        var lastSeq = getLastSeq()
        data.forEach { msg in
            if let seq = Int(msg.id), seq > lastSeq ?? 0 {
                lastSeq = seq
            }
        }
        if let lastSeq {
            try? SettingsOpr.shared.upsert(name: .lastSeqOfFetchedTeamMsg, value: lastSeq)
        }
    }
}
