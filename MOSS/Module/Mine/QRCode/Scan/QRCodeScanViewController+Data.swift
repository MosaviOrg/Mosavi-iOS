//
//  QRCodeScanViewController+Data.swift
//  MOSS
//

import MossNostrKit

enum QRCodeScanData {
    case NostrString(code: String)
    /// If it is an Npubkey, returns the Npubkey
    case Npubkey(code: String, npub: String)
    /// If it is a Pubkey, returns the Pubkey
    case Pubkey(code: String, pubkey: String)
    case GroupApply(code: String)
    case ChannelApply(code: String)
    case Unknown(code: String)

    var value: String {
        switch self {
        case .NostrString(let code):
            return code
        case .Npubkey(let code, _):
            return code
        case .Pubkey(let code, _):
            return code
        case .GroupApply(let code):
            return code
        case .ChannelApply(let code):
            return code
        case .Unknown(let code):
            return code
        }
    }
}

extension QRCodeScanViewController {
    func parseChatResult(code: String) -> QRCodeScanData {
        if code.hasPrefix(Nostr.nostrPrefix) {
            return parseNostrString(code: code)
        }
        if code.lowercased().hasPrefix(QRCODE_PREFIX.lowercased()) {
            return parseMossQRCode(code: code)
        }
        return .Unknown(code: code)
    }

    func parseMossQRCode(code: String) -> QRCodeScanData {
        guard let encodedCode = code.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: encodedCode),
              let host = url.host?.trimmed.lowercased()
        else {
            return .Unknown(code: code)
        }

        if host == QRCODE_GROUP_APPLY.lowercased() {
            return .GroupApply(code: code)
        }
        if host == QRCODE_CHANNEL_APPLY.lowercased() {
            return .ChannelApply(code: code)
        }
        return .Unknown(code: code)
    }

    func parseNostrString(code: String) -> QRCodeScanData {
        var newCode = code
        if newCode.hasPrefix(Nostr.nostrPrefix) {
            newCode = String(newCode.dropFirst(Nostr.nostrPrefix.count))
        }
        if newCode.isValidNpub {
            return .Npubkey(code: code, npub: newCode)
        } else if newCode.isValidPubkeyHex {
            return .Pubkey(code: code, pubkey: newCode)
        }
        return .NostrString(code: code)
    }
}
