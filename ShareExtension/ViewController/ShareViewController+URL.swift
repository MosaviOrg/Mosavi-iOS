//
//  ShareViewController+URL.swift
//  MOSS
//

import Foundation

extension ShareViewController {
    func processURL(_ provider: AttachMentProvider) -> Bool {
        let attachment = provider.attachment
        guard attachment.hasItemConformingToTypeIdentifier(Defines.urlType) else {
            return false
        }
        dispatchGroup.enter()

        attachment.loadItem(forTypeIdentifier: Defines.urlType) { [weak self] (item, error) in
            guard let self = self, let url = item as? URL else {
                self?.dispatchGroup.leave()
                return
            }

            let webUrl = url.absoluteString
            if webUrl.hasPrefix("http") {
                ExtensionILog("ShareViewController processURL URL: \(webUrl)")
                sharedURLs.append(webUrl)
                viewModel.website = SharedWebsite(title: provider.contentText, url: url)
            }
            self.dispatchGroup.leave()
        }
        return true
    }
}
