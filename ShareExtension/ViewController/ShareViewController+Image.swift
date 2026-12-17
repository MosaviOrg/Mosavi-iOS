//
//  ShareViewController+Image.swift
//  MOSS
//

import Foundation
import MossKitExtension
import UIKit

extension ShareViewController {
    func processImage(_ provider: AttachMentProvider) -> Bool {
        let attachment = provider.attachment
        guard attachment.hasItemConformingToTypeIdentifier(Defines.imageType) else {
            return false
        }
        dispatchGroup.enter()

        attachment.loadItem(forTypeIdentifier: Defines.imageType) { [weak self] (item, error) in
            guard let self else {
                self?.dispatchGroup.leave()
                return
            }
            if let url = item as? URL {
                ExtensionILog("ShareViewController ProcessImage Image URL: \(url)")

                if let savedPath = saveImageToSharedContainer(url) {
                    sharedImages.append(savedPath)
                    viewModel.media.append(SharedMedia(url: url, type: .image))
                }
            } else if let image = item as? UIImage {
                ExtensionILog("ShareViewController ProcessImage Image: \(image)")

                if let savedPath = saveImageToSharedContainer(image) {
                    sharedImages.append(savedPath.path)
                    viewModel.media.append(SharedMedia(url: savedPath, type: .image))
                }
            }
            self.dispatchGroup.leave()
        }
        return true
    }

    private func saveImageToSharedContainer(_ image: UIImage) -> URL? {
        guard let sharedContainerURL = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroupIdentifier) else {
            return nil
        }
        let time = Date().currentTimeMillis
        let fileName = "ShareImage_\(time).jpg"
        let destinationURL = sharedContainerURL.appendingPathComponent(fileName)

        guard let imageData = image.jpegData(compressionQuality: 0.9) else {
            ExtensionELog("Failed to convert image to JPEG data")
            return nil
        }

        do {
            try imageData.write(to: destinationURL)
            ExtensionILog("Image saved to shared container at: \(destinationURL)")
            return destinationURL
        } catch {
            ExtensionELog("Failed to save image: \(error)")
            return nil
        }
    }

    private func saveImageToSharedContainer(_ imageURL: URL) -> String? {
        let fileManager = FileManager.default
        guard let sharedContainerURL = fileManager.containerURL(forSecurityApplicationGroupIdentifier: appGroupIdentifier) else {
            return nil
        }
        let fileName = newFileName(imageURL.lastPathComponent)
        let destinationURL = sharedContainerURL.appendingPathComponent(fileName)

        if fileManager.fileExists(atPath: destinationURL.path) {
            try? fileManager.removeItem(at: destinationURL)
        }

        do {
            try fileManager.copyItem(at: imageURL, to: destinationURL)
            ExtensionILog("Image copied to shared container at: \(destinationURL)")
            return destinationURL.absoluteString
        } catch {
            ExtensionELog("Failed to save image: \(error)")
        }
        return nil
    }
}
