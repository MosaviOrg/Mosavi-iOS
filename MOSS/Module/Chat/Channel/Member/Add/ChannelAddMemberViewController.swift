//
//  ChannelAddMemberViewController.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import MossClientRelay
import Foundation
import MossKit
import MossNostrKit

class ChannelAddMemberViewController: BaseAddMemberViewController {

    let channelId: String
    var membersDidChangeHandler: (() -> Void)?
    /// Pubkeys of contacts already in the channel: grayed out but shown as selected.
    private var alreadyMemberPubkeys = Set<String>()
    /// Pubkeys of contacts blacklisted by the channel: grayed out and shown as unselected.
    private var blockedContactPubkeys = Set<String>()
    /// Pubkeys of contacts who require their own confirmation for channel invitations: adding them requires generating a channel card DM event.
    private var requireApprovalPubkeys = Set<String>()

    private var currentSelectedPubkeys: [String] {
        return bottomView.selectedModels.compactMap { model in
            return model.bottomChatId
        }
    }

    // MARK: - Life Cycle

    init(channelId: String) {
        self.channelId = channelId
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        requestChannelContactStates()
    }

    // MARK: - Override

    override var chatId: String? {
        return channelId
    }

    override var pageTitle: String {
        return "channel_add_channel_members_page_title".localized
    }

    override var contactListMode: ChatAddMemberContactListView.Mode {
        return .addChannelMember
    }

    override var searchMode: ChatMemberSearchView.Mode {
        return .contact
    }

    override func isMemberDisabled(pubkey: String) -> Bool {
        if pubkey == AccountServiceInstance()?.loginPubkey {
            return true
        }
        return alreadyMemberPubkeys.contains(pubkey)
    }

    override func isMemberDisabledUnselected(pubkey: String) -> Bool {
        return blockedContactPubkeys.contains(pubkey)
    }

    override func shouldSelectMember(pubkey: String) -> Bool {
        let selectedCount = currentSelectedPubkeys.count + 1
        guard ChatMemberOperationValidator.validateChannelMemberCount(
            channelId: channelId,
            selectedCount: selectedCount
        ) else {
            return false
        }
        return ChatMemberOperationValidator.validateBatchMemberCount(selectedCount)
    }

    override func finishAddMember() {
        let selectedPubkeyList = currentSelectedPubkeys
        guard !selectedPubkeyList.isEmpty else {
            return
        }
        beginLoading(desc: "channel_add_channel_members_loading_desc_toast".localized)

        Task {
            do {
                try await performWithMinimumDuration {
                    let eventList = try createInviteEventList(selectedPubkeys: selectedPubkeyList)
                    try await channelService?.addMember(
                        id: channelId,
                        members: selectedPubkeyList,
                        eventList: eventList
                    )
                }
                await MainActor.run {
                    self.endLoading()
                    let handler = self.membersDidChangeHandler
                    self.navigationController?.dismiss(animated: true) {
                        handler?()
                    }
                }
            } catch {
                ChatELog("Channel add member error: \(error)")
                await MainActor.run {
                    self.endLoading()
                    error.showApiErrorToast()
                }
            }
        }
    }

    // MARK: - Contact State

    private func requestChannelContactStates() {
        beginLoading()
        let selfPubkey = AccountServiceInstance()?.loginPubkey
        let allPubkeys = Array(
            Set(
                ContactOpr.shared.list().map(\.pubkey).filter { pubkey in
                    !pubkey.isEmpty && pubkey != selfPubkey
                }
            )
        )
        guard !allPubkeys.isEmpty else {
            applyContactEntries([:])
            endLoading()
            return
        }

        Task { [weak self] in
            guard let self else { return }
            var contactEntriesByPubkey: [String: ChannelContactEntry] = [:]
            do {
                var start = 0
                while start < allPubkeys.count {
                    let end = min(start + 6000, allPubkeys.count)
                    let chunk = Array(allPubkeys[start..<end])
                    if let response = try await channelService?.listChannelContacts(
                        channelId: channelId,
                        pubkeys: chunk
                    ) {
                        response.list.forEach { entry in
                            contactEntriesByPubkey[entry.pubkey] = entry
                        }
                    }
                    start = end
                }
            } catch {
                ChatELog("Fetch channel contact states error: \(error)")
            }
            await MainActor.run {
                self.applyContactEntries(contactEntriesByPubkey)
                self.endLoading()
            }
        }
    }

    private func applyContactEntries(_ contactEntriesByPubkey: [String: ChannelContactEntry]) {
        let alreadyMemberPubkeys = Set(
            contactEntriesByPubkey.compactMap { key, value in
                return value.alreadyMember ? key : nil
            }
        )
        let blockedContactPubkeys = Set(
            contactEntriesByPubkey.compactMap { key, value in
                return value.isBlocked && !value.alreadyMember ? key : nil
            }
        )
        let requireApprovalPubkeys = Set(
            contactEntriesByPubkey.compactMap { key, value in
                return value.requireApproval ? key : nil
            }
        )
        self.alreadyMemberPubkeys = alreadyMemberPubkeys
        self.blockedContactPubkeys = blockedContactPubkeys
        self.requireApprovalPubkeys = requireApprovalPubkeys
        memberView.updateAdditionalMemberStates(
            disabledPubkeys: Array(alreadyMemberPubkeys),
            disabledUnselectedPubkeys: Array(blockedContactPubkeys)
        )
    }

    // MARK: - Event

    private func createInviteEventList(selectedPubkeys: [String]) throws -> [NostrEvent] {
        let selectedRequireApprovalPubkeys = selectedPubkeys.filter { pubkey in
            return requireApprovalPubkeys.contains(pubkey) && canSubmitInviteCardEvent(to: pubkey)
        }
        guard !selectedRequireApprovalPubkeys.isEmpty else {
            return []
        }

        guard let keyPair = AccountServiceInstance()?.keyPair else {
            return []
        }

        let channelEntity = ChannelMetadataOpr.shared.find(id: channelId)
        let payload = MessageChannelCard(
            name: channelEntity?.name ?? "",
            picture: channelEntity?.avatarURL?.absoluteString,
            channelId: channelId
        )
        guard let content = payload.toJsonString() else {
            return []
        }

        let dmSender = SendDirectMessage(keyPair: keyPair)
        return try selectedRequireApprovalPubkeys.map { pubkey in
            try dmSender.generateEvent(
                recipient: pubkey,
                plaintext: content,
                messageType: .channelCard
            )
        }
    }

    private func canSubmitInviteCardEvent(to pubkey: String) -> Bool {
        let relationship = ContactRelationshipOpr.shared.getRelationship(with: pubkey)
        // The channel card is a DM event; before submitting it to the server to send on our behalf, filter out user relationships that cannot receive it.
        return !relationship.contains(.blockedFromOther)
            && !relationship.contains(.deletedFromOther)
            && !relationship.contains(.deletedFromMe)
    }
}
