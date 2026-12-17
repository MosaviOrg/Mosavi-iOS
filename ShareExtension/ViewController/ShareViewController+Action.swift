//
//  ShareViewController+Action.swift
//  MOSS
//

import UIKit

extension ShareViewController: ShareExtensionViewDelegate {
    func didClickMenu() {
        saveSharedContent()
        dismissView()
        openApp()
    }

    func didClickClose() {
        dismissView(with: SharedError.userCancelled)
    }
}

extension ShareViewController {

    func dismissView(with error: Error? = nil) {
        ExtensionILog("ShareViewController dismissView with error: \(String(describing: error))")
        if let error {
            dismiss(animated: true)
            self.extensionContext?.cancelRequest(withError: error)
        } else {
            self.extensionContext?.completeRequest(returningItems: [], completionHandler: nil)
        }
    }

    func openApp() {
        let scheme = ExtensionScheme
        let host = ExtensionHost.share
        guard let url = URL(string: "\(scheme)://\(host)") else { return }
        var responder: UIResponder? = self
        while responder != nil {
            if let application = responder as? UIApplication {
                application.open(url)
                break
            }
            responder = responder?.next
        }
    }
}
