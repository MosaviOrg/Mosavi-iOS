//
//  ChatMessageChannelViewController+Delegate.swift
//  MOSS
//

extension ChatMessageChannelViewController: ChatMessageTopViewDelegate {
    func notificationAction() {
        ChannelService.pushChannelNotice(channelId: channelId)
    }
}
