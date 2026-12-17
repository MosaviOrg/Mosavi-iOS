//
//  QRCodeScanViewController+DataChat.swift
//  MOSS
//

import MossNostrKit

extension QRCodeScanViewController {
    // MARK: - QRCode Chat

    func chatScene(result: QRCodeScanData) {
        switch result {
        case .NostrString(let code), .Npubkey(let code, _), .Pubkey(let code, _):
            handleUserQRCode(code: code)
        case .GroupApply(let code):
            handleGroupQRCode(code: code)
        case .ChannelApply(let code):
            handleChannelQRCode(code: code)
        case .Unknown(let code):
            handleUnknownQRCode(code: code)
        }
    }

    private func handleUserQRCode(code: String) {
        var newCode = code
        if newCode.hasPrefix(Nostr.nostrPrefix) {
            newCode = String(newCode.dropFirst(Nostr.nostrPrefix.count))
        }
        var publicKey: PublicKey?
        if newCode.isValidNpub {
            publicKey = PublicKey(npub: newCode)
        } else if newCode.isValidPubkeyHex {
            publicKey = PublicKey(hex: newCode)
        }
        if let publicKey {
            let config = PushContactProfileConfiguration(
                pubkeyHex: publicKey.hex,
                navigation: navigationController,
                completion: { [weak self] success in
                    guard let self else { return }
                    if success {
                        navigationController?.removeViewController(ofType: QRCodeScanViewController.self)
                    } else {
                        startRunning()
                    }
                })
            ContactServiceInstance()?.pushContactProfile(with: config)
        } else {
            startRunning()
        }
    }

    private func handleGroupQRCode(code: String) {
        qrCodeService?.handleGroupQRCode(
            content: code,
            onSuccess: { [weak self] in
                self?.navigationController?.removeViewController(ofType: QRCodeScanViewController.self)
            },
            onFailure: { [weak self] in
                self?.startRunning()
            }
        )
    }

    private func handleChannelQRCode(code: String) {
        qrCodeService?.handleChannelQRCode(
            content: code,
            onSuccess: { [weak self] in
                self?.navigationController?.removeViewController(ofType: QRCodeScanViewController.self)
            },
            onFailure: { [weak self] in
                self?.startRunning()
            }
        )
    }

    private func handleUnknownQRCode(code: String) {
        Task { @MainActor [weak self] in
            guard let self else { return }
            let success = await qrCodeService?.handleUnrecognizedQRCodeContent(code)
            if success == true {
                navigationController?.removeViewController(ofType: QRCodeScanViewController.self)
            } else {
                showCopyAlert(code: code)
            }
        }
    }
}
