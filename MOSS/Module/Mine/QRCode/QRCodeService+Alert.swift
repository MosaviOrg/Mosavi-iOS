//
//  QRCodeService+Alert.swift
//  MOSS
//

import MossClientUI
import Foundation
import MossKit
import UIKit

// MARK: - Alert

extension QRCodeService {
    func showCopyAlert(
        code: String,
        onCopy: (() -> Void)? = nil,
        onDismiss: (() -> Void)? = nil
    ) {
        guard let url = httpURL(from: code) else {
            MSAlert.showAlert(
                title: "",
                message: code,
                leftActionTitle: "chat_message_menu_copy".localized,
                leftHandler: {
                    UIPasteboard.general.string = code
                    MSAlert.showCopiedToast()
                    onCopy?()
                },
                rightHandler: {
                    onDismiss?()
                }
            )
            return
        }
        MSAlert.showAlert(
            title: "",
            message: code,
            leftActionTitle: "chat_message_menu_copy".localized,
            rightActionTitle: "share_qr_code_open_builtin_browser_tip".localized,
            leftHandler: {
                UIPasteboard.general.string = code
                MSAlert.showCopiedToast()
                onCopy?()
            },
            rightHandler: {
                let configuration = WebViewManagerConfiguration(
                    fromViewController: Responder.topViewController,
                    urlString: url.absoluteString
                )
                let manager = WebViewManager(with: configuration)
                manager.presentWebView()
            }
        )
    }
}

// MARK: - Private

private extension QRCodeService {
    func httpURL(from content: String) -> URL? {
        let content = content.trimmed
        guard let components = URLComponents(string: content),
              let scheme = components.scheme?.lowercased(),
              ["http", "https"].contains(scheme),
              let host = components.host?.trimmed,
              host.isEmpty == false
        else {
            return nil
        }
        return components.url
    }
}
