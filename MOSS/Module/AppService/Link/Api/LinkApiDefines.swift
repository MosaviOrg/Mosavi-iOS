//
//  LinkApiDefines.swift
//  MOSS
//

import Foundation

/// Invite link preview request parameters
struct LinkPreviewByCodeRequestParams {
    /// Share link code (e.g. ch_xxx / gr_xxx)
    let linkCode: String

    var queryParameters: [String: Any] {
        [
            "linkCode": linkCode
        ]
    }
}

/// QR code scheme validation request parameters
struct QRCodePreviewRequestParams: Codable {
    /// The scheme in the QR code, without `://`, `:` or query/path
    let scheme: String
}

/// Invite link preview entity type
enum LinkPreviewType: String, Codable {
    case channel
    case group
}

/// Invite link preview (group metadata is a placeholder for now)
struct LinkPreviewGroupMetadataPlaceholder: Codable {}

/// Invite link preview metadata (decoded by type)
enum LinkPreviewMetadata {
    case channel(ChannelApiMetadata)
    case group(LinkPreviewGroupMetadataPlaceholder)
}

/// Invite link preview response data
struct LinkPreviewResponseData: Codable {
    let type: LinkPreviewType
    let metadata: LinkPreviewMetadata

    /// Convenience accessor: only has a value when type=channel
    var channelMetadata: ChannelApiMetadata? {
        guard case let .channel(metadata) = metadata else {
            return nil
        }
        return metadata
    }

    private enum CodingKeys: String, CodingKey {
        case type
        case metadata
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        type = try container.decode(LinkPreviewType.self, forKey: .type)
        switch type {
        case .channel:
            let channelMetadata = try container.decode(ChannelApiMetadata.self, forKey: .metadata)
            metadata = .channel(channelMetadata)
        case .group:
            // swiftlint:disable:next todo
            // TODO: fill in the group metadata schema per the Group API definition later
            let groupMetadata = try container.decode(LinkPreviewGroupMetadataPlaceholder.self, forKey: .metadata)
            metadata = .group(groupMetadata)
        }
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(type, forKey: .type)
        switch metadata {
        case .channel(let channelMetadata):
            try container.encode(channelMetadata, forKey: .metadata)
        case .group(let groupMetadata):
            try container.encode(groupMetadata, forKey: .metadata)
        }
    }
}
