//
//  QRCodeScanViewController+Action.swift
//  MOSS
//

import MossClientUI
import Foundation
import MossNostrKit
import MossKit

extension QRCodeScanViewController {

    @objc func qrcodeButtonAction() {
        if let navigationController = navigationController {
            if let myQRCodeVC = navigationController.viewControllers
                .first(where: { $0 is MyQRCodeViewController }) {
                navigationController.popToViewController(myQRCodeVC, animated: true)
            } else {
                QRCodeServiceInstance()?.showLoginUserQRCode()
            }
        }
    }

    @objc func albumButtonAction() {
        openAlbum()
    }

    func handleQRCodeResult(with code: String?) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            guard let self else {
                return
            }
            qrScannerView.rescan()
            guard let code else {
                MSAlert.showToast(title: "scan_qr_code_error_recognition".localized)
                return
            }
            qrScannerView.stopRunning()

            switch config.scene {
            case .chat:
                let result = parseChatResult(code: code)
                chatScene(result: result)
            }
        }
    }

    func showCopyAlert(code: String) {
        let resumeScanning = { [weak self] in
            // Must delay, because scan session in async queue
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                self?.startRunning()
            }
        }
        guard let service = qrCodeService else {
            resumeScanning()
            return
        }
        service.showCopyAlert(
            code: code,
            onCopy: resumeScanning,
            onDismiss: resumeScanning
        )
    }
}
