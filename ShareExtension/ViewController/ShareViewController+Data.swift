//
//  ShareViewController+Data.swift
//  MOSS
//

import UIKit

extension ShareViewController {
    func handleContext() throws {
        ExtensionILog("ShareViewController handleContext")
        var attachments: [AttachMentProvider] = []
        if let items = extensionContext?.inputItems as? [NSExtensionItem] {
            for item in items {
                let title = item.attributedTitle?.string
                let contentText = item.attributedContentText?.string
                if let itemAttachments = item.attachments {
                    attachments.append(contentsOf: itemAttachments.map { AttachMentProvider(title: title, contentText: contentText, attachment: $0) })
                }
            }
        }

        if attachments.isEmpty {
            ExtensionELog("ShareViewController handleContext attachments is empty")
            throw SharedError.emptyContent
        }
        if attachments.count > limitConfig.maxNumberOfSharedFiles {
            ExtensionELog("ShareViewController handleContext attachments count over limit")
            throw SharedError.fileCountOverLimit
        }

        for attachment in attachments {
            try handleAttachment(attachment)
        }

        observeHandleAttachment()
    }

    func saveSharedContent() {
        var sharedData: [ShareExtensionContentKey: Any] = [:]
        if sharedURLs.count > 0 {
            sharedData[.urls] = sharedURLs
        } else if sharedFiles.count > 0 {
            sharedData[.filePaths] = sharedFiles
            sharedData[.fileNames] = sharedFileNames
        } else if sharedImages.count > 0 || sharedVideos.count > 0 {
            sharedData[.images] = sharedImages
            sharedData[.videos] = sharedVideos
        } else {
            sharedData[.texts] = sharedTexts
        }

        extensionService.sharedData = sharedData
    }

    private func handleAttachment(_ itemProvider: AttachMentProvider) throws {
        if processFile(itemProvider) {
            return
        } else if processImage(itemProvider) {
            return
        } else if processVideo(itemProvider) {
            return
        } else if processURL(itemProvider) {
            return
        } else if processText(itemProvider) {
            return
        } else {
            throw SharedError.emptyContent
        }
    }
}
