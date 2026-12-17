//
//  MossChannelApi.swift
//  MOSS
//

import MossClientNet
import Moya

class MossChannelApi: EncryptedMossApiTarget, LoggingTargetType {
    enum ApiType {
        case createChannel(params: ChannelCreateRequestParams)
        case myChannelList(params: ChannelMyListRequestParams)
        case getChannel(channelId: String)
        case updateChannel(channelId: String, params: ChannelUpdateRequestParams)
        case disbandChannel(channelId: String)
        case joinChannel(channelId: String, params: ChannelJoinRequestParams)
        case quitChannel(channelId: String)
        case updateMyAlias(channelId: String, params: ChannelUpdateMyAliasRequestParams)
        case disableMyHidden(channelId: String, params: ChannelDisableMyHiddenRequestParams)
        case contactList(channelId: String, params: ChannelContactListRequestParams)
        case memberList(channelId: String, params: ChannelMemberListRequestParams)
        case inviteMembers(channelId: String, params: ChannelInviteMembersRequestParams)
        case removeMembers(channelId: String, params: ChannelRemoveMembersRequestParams)
        case addAdmins(channelId: String, params: ChannelAddAdminsRequestParams)
        case removeAdmins(channelId: String, params: ChannelRemoveAdminsRequestParams)
        case addBlacklist(channelId: String, params: ChannelAddBlacklistRequestParams)
        case blacklistList(channelId: String, params: ChannelBlacklistListRequestParams)
        case removeBlacklist(channelId: String, params: ChannelRemoveBlacklistRequestParams)
        case transferOwner(channelId: String, params: ChannelTransferOwnerRequestParams)
        case transferOwnerAction(
            channelId: String,
            applyId: String,
            params: ChannelTransferOwnerActionRequestParams
        )
        case channelNoticeList
        case deleteChannelNotices(params: ChannelNoticeDeleteRequestParams)
    }

    let type: ApiType

    var shouldLogging: Bool { true }

    init(type: ApiType) {
        self.type = type
    }

    override var path: String {
        switch type {
        case .createChannel:
            return "/v1/channels"
        case .myChannelList:
            return "/api/v1/me/channels"
        case .getChannel(let channelId):
            return "/v1/channels/\(channelId)"
        case .updateChannel(let channelId, _):
            return "/v1/channels/\(channelId)"
        case .disbandChannel(let channelId):
            return "/v1/channels/\(channelId)"
        case .joinChannel(let channelId, _):
            return "/v1/channels/\(channelId)/join"
        case .quitChannel(let channelId):
            return "/v1/channels/\(channelId)/member/quit"
        case .updateMyAlias(let channelId, _):
            return "/v1/channels/\(channelId)/member/alias"
        case .disableMyHidden(let channelId, _):
            return "/v1/channels/\(channelId)/member/hidden"
        case .contactList(let channelId, _):
            return "/v1/channels/\(channelId)/contacts"
        case .memberList(let channelId, _):
            return "/v1/channels/\(channelId)/members"
        case .inviteMembers(let channelId, _):
            return "/v1/channels/\(channelId)/members/invite"
        case .removeMembers(let channelId, _):
            return "/v1/channels/\(channelId)/members/remove"
        case .addAdmins(let channelId, _):
            return "/v1/channels/\(channelId)/admins"
        case .removeAdmins(let channelId, _):
            return "/v1/channels/\(channelId)/admins/remove"
        case .addBlacklist(let channelId, _), .blacklistList(let channelId, _):
            return "/v1/channels/\(channelId)/blacklist"
        case .removeBlacklist(let channelId, _):
            return "/v1/channels/\(channelId)/blacklist/remove"
        case .transferOwner(let channelId, _):
            return "/v1/channels/\(channelId)/owner/change"
        case .transferOwnerAction(let channelId, let applyId, _):
            return "/v1/channels/\(channelId)/owner/change/\(applyId)"
        case .channelNoticeList:
            return "/v1/channels/notices"
        case .deleteChannelNotices:
            return "/v1/channels/removeNotices"
        }
    }

    override var method: Moya.Method {
        switch type {
        case .myChannelList, .getChannel, .memberList, .blacklistList, .channelNoticeList:
            return .get
        case .disbandChannel, .quitChannel:
            return .delete
        case .updateChannel, .updateMyAlias, .disableMyHidden:
            return .put
        case .createChannel,
             .joinChannel,
             .contactList,
             .inviteMembers,
             .removeMembers,
             .addAdmins,
             .removeAdmins,
             .addBlacklist,
             .removeBlacklist:
            return .post
        case .transferOwner, .transferOwnerAction, .deleteChannelNotices:
            return .post
        }
    }

    override var task: Moya.Task {
        switch type {
        case .createChannel(let params):
            return .requestJSONEncodable(params)
        case .myChannelList(let params):
            return .requestParameters(
                parameters: params.queryParameters,
                encoding: URLEncoding.queryString
            )
        case .getChannel:
            return .requestPlain
        case .updateChannel(_, let params):
            return .requestJSONEncodable(params)
        case .disbandChannel:
            return .requestPlain
        case .joinChannel(_, let params):
            return .requestJSONEncodable(params)
        case .quitChannel:
            return .requestPlain
        case .updateMyAlias(_, let params):
            return .requestJSONEncodable(params)
        case .disableMyHidden(_, let params):
            return .requestJSONEncodable(params)
        case .contactList(_, let params):
            return .requestJSONEncodable(params)
        case .memberList(_, let params):
            return .requestParameters(
                parameters: params.queryParameters,
                encoding: URLEncoding.queryString
            )
        case .inviteMembers(_, let params):
            return .requestJSONEncodable(params)
        case .removeMembers(_, let params):
            return .requestJSONEncodable(params)
        case .addAdmins(_, let params):
            return .requestJSONEncodable(params)
        case .removeAdmins(_, let params):
            return .requestJSONEncodable(params)
        case .addBlacklist(_, let params):
            return .requestJSONEncodable(params)
        case .blacklistList(_, let params):
            return .requestParameters(
                parameters: params.queryParameters,
                encoding: URLEncoding.queryString
            )
        case .removeBlacklist(_, let params):
            return .requestJSONEncodable(params)
        case .transferOwner(_, let params):
            return .requestJSONEncodable(params)
        case .transferOwnerAction(_, _, let params):
            return .requestJSONEncodable(params)
        case .channelNoticeList:
            return .requestPlain
        case .deleteChannelNotices(let params):
            return .requestJSONEncodable(params)
        }
    }
}
