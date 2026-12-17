//
//  ChannelApiNoticeRequest.swift
//  MOSS
//

/// Delete channel notification request parameters
struct ChannelNoticeDeleteRequestParams: Codable {
    /// IDs of the notifications to delete. Pass an empty array to clear all channel notifications of the current user.
    var noticeIds: [String]
}
