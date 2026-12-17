//
//  RelayDetailBaseUI.swift
//  MOSS
//

import Foundation
import MossNostrKit

/// Relay detail page tableview secion type
/// There are max 6 sections
enum RelayDetailSectionType: Int, CaseIterable {
    case profile
    case contact
    case version
    case supportedNips
    case tags
    case limitation
}

/// Relay Detail page tableview cell type
enum RelayDetailCellType: CaseIterable {
    case profile
    case relayUrl

    case contact
    case description
    case paymentsUrl
    case software

    case version

    case supportedNips

    case tags
    case postingPolicy

    case limitation

    var cellHeight: CGFloat {
        switch self {
        case .profile:
            return RelayDetailBaseUI.ProfileHeight
        default:
            return UITableView.automaticDimension
        }
    }

    var cellClass: UITableViewCell.Type {
        switch self {
        case .profile:
            return RelayDetailProfileCell.self
        default:
            return RelayDetailTextCell.self
        }
    }

    var cellIdentifier: String {
        switch self {
        case .profile:
            return RelayDetailProfileCell.cellIdentifier
        default:
            return RelayDetailTextCell.cellIdentifier
        }
    }

    var cellTitle: String {
        switch self {
        case .profile:
            return ""
        case .relayUrl:
            return "relays_detail_url".localized
        case .contact:
            return "relays_detail_contact".localized
        case .description:
            return "relays_detail_description".localized
        case .paymentsUrl:
            return "relays_detail_payments_url".localized
        case .software:
            return "relays_detail_software".localized
        case .version:
            return "relays_detail_version".localized
        case .supportedNips:
            return "relays_detail_NIP".localized
        case .tags:
            return "relays_detail_tags".localized
        case .postingPolicy:
            return "relays_detail_posting_policy".localized
        case .limitation:
            return "relays_detail_limitation".localized
        }
    }

    func cellContent(relayInfo: RelayInfo, relayURL: URL) -> String? {
        var result = ""
        switch self {
        case .relayUrl:
            return relayURL.absoluteString
        case .contact:
            return relayInfo.contact
        case .description:
            return relayInfo.description
        case .paymentsUrl:
            return relayInfo.paymentsUrl
        case .software:
            return relayInfo.software
        case .version:
            return relayInfo.version
        case .supportedNips:
            relayInfo.supportedNips?.forEach({ nip in
                result += "\(nip), "
            })
            result.removeLast(2)
            return result
        case .tags:
            relayInfo.tags?.forEach({ tag in
                result += "\(tag), "
            })
            result.removeLast(2)
            return result
        case .postingPolicy:
            return relayInfo.postingPolicy
        case .limitation:
            return limitationContent(relayInfo: relayInfo)
        default:
            break
        }
        return result
    }

    private func limitationContent(relayInfo: RelayInfo) -> String {
        guard let limitation = relayInfo.limitation else {
            return ""
        }

        var details: [String] = []

        func appendDetail(key: String, value: Any?) {
            if let value = value {
                details.append("\(key.localized): \(value)")
            }
        }

        func appendDetail(key: String, boolValue: Bool?) {
            if let boolValue = boolValue {
                let text = boolValue ? "relays_detail_yes".localized : "relays_detail_no".localized
                details.append("\(key.localized): \(text)")
            }
        }

        appendDetail(key: "relays_detail_max_message_length", value: limitation.maxMessageLength)
        appendDetail(key: "relays_detail_max_subscriptions", value: limitation.maxSubscriptions)
        appendDetail(key: "relays_detail_max_filters", value: limitation.maxFilters)
        appendDetail(key: "relays_detail_max_limit", value: limitation.maxLimit)
        appendDetail(key: "relays_detail_max_subid_length", value: limitation.maxSubidLength)
        appendDetail(key: "relays_detail_max_event_tags", value: limitation.maxEventTags)
        appendDetail(key: "relays_detail_max_content_length", value: limitation.maxContentLength)
        appendDetail(key: "relays_detail_min_pow_difficulty", value: limitation.minPowDifficulty)
        appendDetail(key: "relays_detail_created_at_upper_limit", value: limitation.createdAtUpperLimit)
        appendDetail(key: "relays_detail_created_at_lower_limit", value: limitation.createdAtLowerLimit)
        appendDetail(key: "relays_detail_auth_required", boolValue: limitation.authRequired)
        appendDetail(key: "relays_detail_payment_required", boolValue: limitation.paymentRequired)
        appendDetail(key: "relays_detail_restricted_writes", boolValue: limitation.restrictedWrites)

        return details.joined(separator: "\n")
    }
}

struct RelayDetailBaseUI {
    static let ProfileHeight = 96.0
    
    static let avatarWH = 80.0
    static let contentLROffset = 16
}
