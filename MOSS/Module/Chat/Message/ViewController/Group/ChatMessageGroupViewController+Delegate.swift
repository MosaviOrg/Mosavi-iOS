//
//  ChatMessageGroupViewController+Delegate.swift
//  MOSS
//

extension ChatMessageGroupViewController: ChatMessageTopViewDelegate {
    func requestAction() {
        GroupService.pushGroupApplyList(groupId: groupId)
    }

    func notificationAction() {
        GroupService.pushGroupNotice(groupId: groupId)
    }

    func groupCallJoinAction() {
        ChatCallServiceInstance.joinGroupCall(chatId: groupId)
    }
}
