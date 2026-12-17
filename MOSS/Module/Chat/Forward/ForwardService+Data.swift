//
//  ForwardService+Data.swift
//  MOSS
//

import MossKit

extension ForwardService {

    /// Name of the directory in the temp directory that holds shared files
    static let sharedFolderName = "sharedFiles"

    /// Path of the directory in the temp directory that holds shared files
    /// /var/..../xxxx-xxxx/tmp/sharedFiles/
    static var sharedFolder: String {
        let tmpPath = NSTemporaryDirectory()
        return "\(tmpPath)\(sharedFolderName)/"
    }

    /// Removes all files under the sharedFolder directory
    static func clearSharedFolder() {
        let folderPath = sharedFolder
        let fileManager = FileManager.default
        let folderURL = URL(fileURLWithPath: folderPath)

        do {
            let contents = try fileManager.contentsOfDirectory(at: folderURL, includingPropertiesForKeys: nil, options: [])
            for fileURL in contents {
                try fileManager.removeItem(at: fileURL)
                ChatILog("ForwardService Removed file at \(fileURL.path)")
            }
        } catch {
            ChatELog("ForwardService Failed to clear shared folder: \(error)")
        }
    }

    func loadExtensionSharedData() -> ForwardSharedData? {
        guard let sharedData = extensionService.sharedData else {
            ChatILog("ForwardService No shared data found")
            return nil
        }
        ChatILog("ForwardService loadSharedResource keys: \(sharedData.keys.sorted())")

        /// Assemble in order
        var sharedItems: [ForwardSharedItem] = []

        // Clear previous shared folder contents
        // Do not clear for now; it could also delete files that failed to send
//        Self.clearSharedFolder()

        appendSharedImages(sharedData: sharedData, sharedItems: &sharedItems)
        appendSharedVideos(sharedData: sharedData, sharedItems: &sharedItems)
        appendSharedURLs(sharedData: sharedData, sharedItems: &sharedItems)
        appendSharedTexts(sharedData: sharedData, sharedItems: &sharedItems)
        appendSharedFiles(sharedData: sharedData, sharedItems: &sharedItems)

        if sharedItems.isEmpty {
            ChatELog("ForwardService No shared content found")
            return nil
        }
        let data = ForwardSharedData(items: sharedItems)
        ChatILog("ForwardService sharedData count: \(data.count)")

        return data
    }

    private func appendSharedImages(sharedData: [ShareExtensionContentKey: Any], sharedItems: inout [ForwardSharedItem]) {
        // After moving the image, use the local type
        if let imagePaths = sharedData[.images] as? [String] {
            imagePaths.forEach { path in
                if let url = URL(string: path),
                   let newURL = moveToSharedFolder(url) {
                    let image = ForwardSharedItem.Image.local(url: newURL)
                    sharedItems.append(.image(image))
                }
            }
        }
    }

    private func appendSharedVideos(sharedData: [ShareExtensionContentKey: Any], sharedItems: inout [ForwardSharedItem]) {
        // After moving the video, use the local type
        if let videoPaths = sharedData[.videos] as? [String] {
            videoPaths.forEach { path in
                if let url = URL(string: path),
                   let newURL = moveToSharedFolder(url) {
                    let video = ForwardSharedItem.Video.local(url: newURL)
                    sharedItems.append(.video(video))
                }
            }
        }
    }

    private func appendSharedURLs(sharedData: [ShareExtensionContentKey: Any], sharedItems: inout [ForwardSharedItem]) {
        if let urlStrings = sharedData[.urls] as? [String] {
            urlStrings.forEach({ urlString in
                if let url = URL(string: urlString) {
                    sharedItems.append(.url(url))
                }
            })
        }
    }

    private func appendSharedTexts(sharedData: [ShareExtensionContentKey: Any], sharedItems: inout [ForwardSharedItem]) {
        if let texts = sharedData[.texts] as? [String] {
            texts.forEach { text in
                let plainText = text.trimmed
                if !plainText.isEmpty {
                    sharedItems.append(.text(plainText))
                }
            }
        }
    }

    private func appendSharedFiles(sharedData: [ShareExtensionContentKey: Any], sharedItems: inout [ForwardSharedItem]) {
        /// After moving the file, use the local type
        if let filePaths = sharedData[.filePaths] as? [String],
           let fileNames = sharedData[.fileNames] as? [String],
           filePaths.count == fileNames.count {
            zip(filePaths, fileNames).forEach({ (path, name) in
                if let url = URL(string: path),
                   let newURL = moveToSharedFolder(url) {
                    let file = ForwardSharedItem.File.local(url: newURL, name: name)
                    sharedItems.append(.file(file))
                }
            })
        }
    }

    /// Moves the file into the sharing directory in the temp directory
    /// - Returns: The file path after the move
    func moveToSharedFolder(_ filePath: URL) -> URL? {
        usleep(1000) // ensure file names do not collide
        let originalPath = filePath.path
        let currentTimeMillis = Date().currentTimeMillis
        let ext = filePath.pathExtension
        let toPath = ForwardService.sharedFolder + "/" + String(currentTimeMillis) + "." + ext

        do {
            try FileManager.default.moveItem(at: originalPath, to: toPath)
            ChatILog("ForwardService Move file \(originalPath) to \(toPath) success")
            return URL(fileURLWithPath: toPath)
        } catch {
            ChatELog("ForwardService Move file \(originalPath) to \(toPath) failed: \(error)")
            return nil
        }
    }

}
