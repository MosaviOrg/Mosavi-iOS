//
//  GroupChatMemberListViewController+Action.swift
//  MOSS
//

import Foundation
import SnapKit
import MossKit

extension GroupChatMemberListViewController {
    func beginSearch() {
        searchBar.isHidden = false
        searchBar.becomeFirstResponder()
        navigationController?.navigationBar.isHidden = true
        nx_navigationBar?.isHidden = true
        UIView.animate(withDuration: 0.25) {
            self.searchBar.setShowsCancelButton(true, animated: true)
            self.searchBar.snp.remakeConstraints { make in
                make.left.right.equalToSuperview()
                make.height.equalTo(ChatBaseUI.Member.SearchCellHeight)
                make.top.equalToSuperview().offset(SAFE_AREA_INSETS.top)
            }
            self.collectionView.snp.remakeConstraints { make in
                make.left.right.bottom.equalToSuperview()
                make.top.equalToSuperview().offset(SAFE_AREA_INSETS.top)
            }
            self.searchBar.alpha = 1.0
            self.searchView.isHidden = false
            self.view.layoutIfNeeded()
        }
    }

    func endSearch() {
        searchBar.text = nil
        searchBar.resignFirstResponder()
        navigationController?.navigationBar.isHidden = false
        nx_navigationBar?.isHidden = false
        UIView.animate(withDuration: 0.25) {
            self.searchBar.setShowsCancelButton(false, animated: true)
            self.searchBar.snp.remakeConstraints { make in
                make.left.right.equalToSuperview()
                make.height.equalTo(ChatBaseUI.Member.SearchCellHeight)
                if let nx_navigationBar = self.nx_navigationBar {
                    make.top.equalTo(nx_navigationBar.snp.bottom)
                }
            }
            self.collectionView.snp.remakeConstraints { make in
                make.left.right.bottom.equalToSuperview()
                if let nx_navigationBar = self.nx_navigationBar {
                    make.top.equalTo(nx_navigationBar.snp.bottom)
                }
            }
            self.searchBar.alpha = 0.0
            self.searchView.isHidden = true
            self.view.layoutIfNeeded()
        } completion: { _ in
            self.searchBar.isHidden = true
        }
    }

    func enterMemberPage(pubkey: String?) {
        guard let pubkey else {
            return
        }
        ContactServiceInstance()?.pushContactProfile(with: pubkey)
    }

    func addMember() {
        let addMemberVC = GroupChatAddMemberViewController(groupId: groupId)
        let groupNav = ChatBaseNavigationController(rootViewController: addMemberVC)
        navigationController?.present(groupNav, animated: true)
    }

    func removeMember() {
        let removeMemberVC = GroupRemoveMemberViewController(groupId: groupId)
        let groupNav = ChatBaseNavigationController(rootViewController: removeMemberVC)
        navigationController?.present(groupNav, animated: true)
    }

    func shareGroup() {
        let config = PresentContactListConfiguration(
            enterFrom: .groupShare,
            chatId: groupId,
            confirmBlock: { [weak self] pubkey, extraText in
                guard let self else { return }
                guard let keyPair = AccountServiceInstance()?.keyPair else {
                    return
                }
                let msgSender = ChatMsgSender(chatId: pubkey, chatType: .dm, keyPair: keyPair)
                _ = try? msgSender.sendGroupCard(groupId: groupId)
                if let extraText, extraText.count > 0 {
                    _ = try? msgSender.sendText(plaintext: extraText)
                }
            }
        )
        ContactServiceInstance()?.presentContactList(config: config)
    }
}
