//
//  MossGroupChatApi.swift
//  MOSS
//

import MossClientNet
import MossClientCore
import Moya

class MossGroupChatApi: EncryptedMossApiTarget, LoggingTargetType {
    enum ApiType {
        case getBotPubkey
        // The following are the new Group scheme APIs
        case createGroup(params: GroupChatCreateParams)
        case updateGroupMetadata(groupId: String, params: GroupChatUpdateMetadataRequestParams)
        case groupGenkeyList(params: GroupChatPaginatedRequestParams)
        case groupMetadataList(params: GroupChatPaginatedRequestParams)
        case groupMemberList(params: GroupChatPaginatedRequestParams)
        case groupLatestGenkeyList
        case groupUpgrade(params: GroupChatUpgradeRequestParams)
        case updateGenkey(groupId: String, params: GroupChatUpdateGenkeyRequestParams)
        case addGroupAdmins(groupId: String, params: GroupChatUpdateAdminRequestParams)
        case removeGroupAdmins(groupId: String, params: GroupChatUpdateAdminRequestParams)
        case addGroupMembers(groupId: String, params: GroupChatUpdateMemberRequestParams)
        case removeGroupMembers(groupId: String, params: GroupChatUpdateMemberRequestParams)
        case inviteGroupMembers(groupId: String, params: GroupChatInviteMemberRequestParams)
        case joinGroupV2(groupId: String, params: GroupChatJoinRequestParams)
        case submitGroupGenkey(groupId: String, params: GroupChatJoinGenkeyRequestParams)
        case joinRequestList(params: GroupJoinRequestListRequestParams)
        case joinRequestHandle(groupId: String, params: GroupJoinRequestHandleRequestParams)
        case updateMemberAlias(groupId: String, params: GroupChatUpdateMemberAliasRequestParams)
        case leaveGroup(groupId: String, params: GroupChatLeaveGroupRequestParams)
        case disbandGroup(groupId: String, params: GroupChatDisbandRequestParams)
        case changeOwner(groupId: String, params: GroupChatChangeOwnerRequestParams)
        case changeOwnerAction(groupId: String, applyId: String, params: GroupChatChangeOwnerActionRequestParams)
        case syncGroupData(groupId: String, versionNumber: GroupVersionNumber)
        case groupNoticeList
        case deleteGroupNotices(params: GroupChatNoticeDeleteRequestParams)
    }

    let type: ApiType

    var shouldLogging: Bool {
        switch type {
        case .groupGenkeyList, .groupMetadataList, .groupMemberList:
            return false
        default:
            return true
        }
    }

    init(type: ApiType) {
        self.type = type
    }

    override var shouldEncrypt: Bool {
        switch type {
        case .getBotPubkey:
            return false
        default:
            return super.shouldEncrypt
        }
    }

    override var path: String {
        switch type {
        case .getBotPubkey:
            return "/api/v1/group/bot"
        case .createGroup:
            return "/v1/groups/create"
        case .updateGroupMetadata(let groupId, _):
            return "/v1/groups/\(groupId)/metadata/update"
        case .groupGenkeyList:
            return "/v1/groups/genkey/list"
        case .groupMetadataList:
            return "/v1/groups/metadata/list"
        case .groupMemberList:
            return "/v1/groups/member/list"
        case .groupLatestGenkeyList:
            return "/v1/groups/latestGenkey/list"
        case .groupUpgrade:
            return "/v1/groups/upgrade"
        case .updateGenkey(let groupId, _):
            return "/v1/groups/\(groupId)/genkey/update"
        case .addGroupAdmins(let groupId, _):
            return "/v1/groups/\(groupId)/admin/add"
        case .removeGroupAdmins(let groupId, _):
            return "/v1/groups/\(groupId)/admin/remove"
        case .addGroupMembers(let groupId, _):
            return "/v1/groups/\(groupId)/member/add"
        case .removeGroupMembers(let groupId, _):
            return "/v1/groups/\(groupId)/member/remove"
        case .inviteGroupMembers(let groupId, _):
            return "/v1/groups/\(groupId)/member/invite"
        case .joinGroupV2(let groupId, _):
            return "/v1/groups/\(groupId)/member/join"
        case .submitGroupGenkey(let groupId, _):
            return "/v1/groups/\(groupId)/member/join/genkey"
        case .joinRequestList(let params):
            return "/v1/groups/\(params.groupId)/joinRequests"
        case .joinRequestHandle(let groupId, _):
            return "/v1/groups/\(groupId)/joinRequests/handle"
        case .updateMemberAlias(let groupId, _):
            return "/v1/groups/\(groupId)/member/alias"
        case .leaveGroup(let groupId, _):
            return "/v1/groups/\(groupId)/member/quit"
        case .disbandGroup(let groupId, _):
            return "/v1/groups/\(groupId)/disband"
        case .changeOwner(let groupId, _):
            return "/v1/groups/\(groupId)/owner/change"
        case .changeOwnerAction(let groupId, let applyId, _):
            return "/v1/groups/\(groupId)/owner/change/\(applyId)"
        case .syncGroupData(let groupId, _):
            return "/v1/groups/\(groupId)/sync"
        case .groupNoticeList:
            return "/v1/groups/notices"
        case .deleteGroupNotices:
            return "/v1/groups/removeNotices"
        }
    }

    override var method: Moya.Method {
        switch type {
        case .getBotPubkey, .groupLatestGenkeyList, .joinRequestList, .groupNoticeList:
            return .get
        default:
            return .post
        }
    }

    override var task: Moya.Task {
        switch type {
        case .getBotPubkey, .groupLatestGenkeyList, .groupNoticeList:
            return .requestPlain
        case .createGroup(let params):
            return .requestJSONEncodable(params)
        case .updateGroupMetadata(_, let params):
            return .requestJSONEncodable(params)
        case .groupGenkeyList(let params), .groupMetadataList(let params), .groupMemberList(let params):
            var urlParameters = ["requestId": params.requestId]
            if let index = params.index {
                urlParameters["index"] = index
            }
            var body: Data = Data()
            do {
                let jsonEncoder = JSONEncoder()
                jsonEncoder.outputFormatting = .sortedKeys
                body = try jsonEncoder.encode(["groupList": params.groupList ?? []])
            } catch {
                MSLogger.error(
                    "🛜🛜🛜 Moss Api Service: \(self.path) encode body: \(params) error: \(error)",
                    category: .network
                )
            }
            return .requestCompositeData(bodyData: body, urlParameters: urlParameters)
        case .groupUpgrade(let params):
            return .requestJSONEncodable(params)
        case .updateGenkey(_, let params):
            return .requestJSONEncodable(params)
        case .addGroupAdmins(_, let params):
            return .requestJSONEncodable(params)
        case .removeGroupAdmins(_, let params):
            return .requestJSONEncodable(params)
        case .addGroupMembers(_, let params):
            return .requestJSONEncodable(params)
        case .removeGroupMembers(_, let params):
            return .requestJSONEncodable(params)
        case .inviteGroupMembers(_, let params):
            return .requestJSONEncodable(params)
        case .joinGroupV2(_, let params):
            return .requestJSONEncodable(params)
        case .submitGroupGenkey(_, let params):
            return .requestJSONEncodable(params)
        case .joinRequestList(let params):
            return .requestParameters(
                parameters: ["page": params.page, "pageSize": params.pageSize],
                encoding: URLEncoding.queryString
            )
        case .joinRequestHandle(_, let params):
            return .requestJSONEncodable(params)
        case .updateMemberAlias(_, let params):
            return .requestJSONEncodable(params)
        case .leaveGroup(_, let params):
            return .requestJSONEncodable(params)
        case .disbandGroup(_, let params):
            return .requestJSONEncodable(params)
        case .changeOwner(_, let params):
            return .requestJSONEncodable(params)
        case .changeOwnerAction(_, _, let params):
            return .requestJSONEncodable(params)
        case .syncGroupData(_, let versionNumber):
            let params = ["versionNumber": versionNumber]
            return .requestJSONEncodable(params)
        case .deleteGroupNotices(let params):
            return .requestJSONEncodable(params)
        }
    }
}
