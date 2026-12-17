//
//  ChatMessageBaseViewController+File.swift
//  MOSS
//

import MossClientUI
import UniformTypeIdentifiers
import MossNostrKit
import MossKit

extension ChatMessageBaseViewController: UIDocumentPickerDelegate {

    struct FileItem {
        let name: String
        let path: String
        let size: Int64
    }

    func openDocumentPicker() {
        let documentPicker = UIDocumentPickerViewController(forOpeningContentTypes: [UTType.data])
        documentPicker.delegate = self
//        documentPicker.allowsMultipleSelection = true
        present(documentPicker, animated: true, completion: nil)
    }

    // MARK: - UIDocumentPickerDelegate

    func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
        // Sending single file
        let files = processFileURLs(fileURLs: urls)
        guard let firstFile = files.first else {
            ChatILog("MessageBaseVC No files selected")
            return
        }
        do {
            try _sendFile(file: firstFile)
        } catch {
            ChatELog("MessageBaseVC _sendFile error: \(error)")
        }
    }

    func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
    }

    // MARK: Process file and sending

    private func _sendFile(file: FileItem) throws {
        dismiss(animated: true, completion: nil)
        guard !performBeforeSending() else {
            return
        }
        // file size limit
        let fileSize = file.size
        let fileSizeLimit = AppSettings.Chat.maxMbOfMsgFile * 1024 * 1024
        if fileSize > fileSizeLimit {
            let fizeSizeText = "\(AppSettings.Chat.maxMbOfMsgFile)MB"
            let fileSizeTip = String(format: "file_size_tips_ios".localized, fizeSizeText)
            MSAlert.showSingleAlert(title: fileSizeTip)
            return
        }

        let filePath = file.path
        let cacheFilePath = try getFilePath(filePath)

        // copy file to file cache folder
        try FileManager.default.copyItem(at: filePath, to: cacheFilePath)
        let relativePath = FileManager.getRelativePath(cacheFilePath)

        try manager?.sender.sendFile(path: relativePath, fileName: file.name, fileSize: fileSize)
    }

    /// Gets the absolute path of the file.
    /// - Parameter
    ///   - originalPath: Original file path.
    /// - Returns: FileCachePath + <currentTimeMillis>.<ext>
    private func getFilePath(_ originalPath: String) throws -> String {
        guard let pubkey = manager?.keyPair.publicKeyHex else {
            throw ChatMsgSendSerivceError.noKeyPair
        }
        let fileCachePath = MessageUtils.userFileCachePath(pubkey: pubkey)
        let currentTimeMillis = Date().currentTimeMillis
        let url = URL(fileURLWithPath: originalPath)
        let ext = url.pathExtension

        let filepath = fileCachePath + "/" + String(currentTimeMillis) + "." + ext
        return filepath
    }

    private func processFileURLs(fileURLs: [URL]) -> [FileItem] {
        var files: [FileItem] = []

        for url in fileURLs {
            // Start accessing the security-scoped resource.
            guard url.startAccessingSecurityScopedResource() else {
                return files
            }

            let fileName = url.lastPathComponent
            let fileURL = url.relativePath
            let fileSize = FileManager.getFileSize(url) ?? 0

            files.append(FileItem(name: fileName, path: fileURL, size: fileSize))
        }

        return files
    }
}
