//
//  QRCodeServiceProtocol.swift
//  MOSS
//

import Foundation
import MossKit

enum QRCodeScanScene {
    case chat
}

struct QRCodeScanConfiguration {
    typealias QRCodeScanHandler = (QRCodeScanData) -> Void

    let scene: QRCodeScanScene
    var hideMyQRCode: Bool = false
    var handler: QRCodeScanHandler?
}

protocol QRCodeServiceProtocol: MSServiceProtocol {

    /// Show current login user qrcode page
    func showLoginUserQRCode()

    /// Show other user qrcode page
    /// - Parameter pubkey: user pubkey
    func showQRCode(pubkey: String)

    /// Show group qrcode page
    /// - Parameter groupId: group id
    func showQRCode(groupId: String)

    /// Show channel qrcode page
    /// - Parameter channelId: channel id
    func showQRCode(channelId: String)

    /// Show qrcode scan page with configuration
    func showQRCodeScan(config: QRCodeScanConfiguration)

    /// Deal with qrcode content
    func handleQRCodeContent(content: String)

    /// Check whether current url can be handled as external qrcode route
    func canHandleExternalQRCode(url: URL) -> Bool

    /// Handle external qrcode route
    func handleExternalQRCode(url: URL)
}

@discardableResult
func QRCodeServiceInstance() -> QRCodeServiceProtocol? {
    return ServiceCenter.shared.getServiceInstance(QRCodeServiceProtocol.self)
}
