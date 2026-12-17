//
//  AppDelegate+ShareExtension.swift
//  MOSS
//

import MossClientUI
import MossKit

extension AppDelegate {
    /// Checks whether a Share Extension redirect can be handled
    func canHandleShareExtension(url: URL) -> Bool {
        guard AccountServiceInstance()?.isLogin == true else {
            ExtensionILog("AppDelegate canHandleShareExtension: User not logged in")
            return false
        }
        guard url.scheme?.lowercased() == ExtensionScheme.lowercased() else {
            ExtensionELog("AppDelegate canHandleShareExtension: Invalid scheme: \(String(describing: url.scheme))")
            return false
        }
        return url.host == ExtensionHost.share
    }

    func handleShareExtension(url: URL) {
        ExtensionILog("AppDelegate handleShareExtension with url: \(url)")
        let topNav = Responder.topNavigationController
        let topVC = Responder.topViewController
        if topNav != nil || topVC is BaseViewController {
            ForwardServiceInstance.presentShareForwardPage()
        } else {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { [weak self] in
                ExtensionILog("AppDelegate delayed handleShareExtension with url: \(url)")
                self?.handleShareExtension(url: url)
            }
        }
    }

}
