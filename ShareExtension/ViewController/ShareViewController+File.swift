//
//  ShareViewController+File.swift
//  MOSS
//

import Foundation

extension ShareViewController {
    func processFile(_ provider: AttachMentProvider) -> Bool {
        let attachment = provider.attachment
        guard attachment.hasItemConformingToTypeIdentifier(Defines.fileType) else {
            return false
        }

        dispatchGroup.enter()

        attachment.loadItem(forTypeIdentifier: Defines.fileType) { [weak self] (item, error) in
            guard let self = self, let url = item as? URL else {
                self?.dispatchGroup.leave()
                return
            }

            ExtensionILog("ShareViewController processFile URL: \(url)")

            if let savedPath = self.saveFileToSharedContainer(fileURL: url) {
                sharedFiles.append(savedPath)
                let fileName = url.lastPathComponent
                sharedFileNames.append(fileName)
                viewModel.fileURLs.append(url)
            }
            self.dispatchGroup.leave()
        }
        return true
    }

    private func saveFileToSharedContainer(fileURL: URL) -> String? {
        let fileManager = FileManager.default
        guard let sharedContainerURL = fileManager.containerURL(forSecurityApplicationGroupIdentifier: appGroupIdentifier) else {
            return nil
        }

        let fileName = newFileName(fileURL.lastPathComponent)
        let destinationURL = sharedContainerURL.appendingPathComponent(fileName)

        if fileManager.fileExists(atPath: destinationURL.path) {
            try? fileManager.removeItem(at: destinationURL)
        }

        do {
            try fileManager.copyItem(at: fileURL, to: destinationURL)
            ExtensionILog("File copied to shared container at: \(destinationURL)")
            return destinationURL.absoluteString
        } catch {
            ExtensionELog("Failed to save file: \(error)")
            return nil
        }
    }
}
