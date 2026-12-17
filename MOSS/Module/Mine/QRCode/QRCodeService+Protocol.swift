//
//  QRCodeService+Protocol.swift
//  MOSS
//

import MossKit

extension QRCodeService: QRCodeServiceProtocol {
    func showLoginUserQRCode() {
        guard let account = AccountServiceInstance()?.userAccount else {
            return
        }
        let myQrcodeVC = MyQRCodeViewController(userAccount: account)
        Responder.topNavigationController?.pushViewController(myQrcodeVC, animated: true)
    }

    func showQRCode(pubkey: String) {

    }

    func showQRCode(groupId: String) {
        let qrcodeVC = GroupQRCodeViewController(groupId: groupId)
        Responder.topNavigationController?.pushViewController(qrcodeVC, animated: true)
    }

    func showQRCode(channelId: String) {
        let qrcodeVC = ChannelQRCodeViewController(channelId: channelId)
        Responder.topNavigationController?.pushViewController(qrcodeVC, animated: true)
    }

    func showQRCodeScan(config: QRCodeScanConfiguration) {
        if ChatCallServiceInstance.checkInCalling() == true {
            return
        }
        let qrcodeScanVC = QRCodeScanViewController(config: config)
        Responder.topNavigationController?.pushViewController(qrcodeScanVC, animated: true)
    }

    func handleQRCodeContent(content: String) {
        guard AccountServiceInstance()?.isLogin == true else {
            return
        }
        if canHandleUserQRCode(code: content) {
            handleUserQRCode(code: content)
        } else if canHandleMossQRCode(code: content) {
            handleMossQRCode(code: content)
        } else {
            Task { @MainActor [weak self] in
                guard let self else { return }
                let success = await self.handleUnrecognizedQRCodeContent(content)
                if !success {
                    self.showCopyAlert(code: content)
                }
            }
        }
    }

    func canHandleExternalQRCode(url: URL) -> Bool {
        guard AccountServiceInstance()?.isLogin == true else {
            return false
        }
        let content = url.absoluteString.removingPercentEncoding ?? url.absoluteString
        return canHandleUserQRCode(code: content) || canHandleMossQRCode(code: content)
    }

    func handleExternalQRCode(url: URL) {
        let content = url.absoluteString.removingPercentEncoding ?? url.absoluteString
        handleQRCodeContent(content: content)
    }

    func onServiceInit() {

    }
}
