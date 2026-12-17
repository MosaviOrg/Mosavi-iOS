//
//  MessageFileModel.swift
//  MOSS
//

import MossClientNet
import MossClientDB
import MossKit

extension Notification.Name {
    /// Notification for file download success
    /// - object is the MessageFileModel instance
    static var MessageFileDownloadSuccess: Notification.Name {
        return Notification.Name("MessageFileDownloadSuccess")
    }
}

protocol MessageFileModelDelegate: AnyObject {
    func fileDownloadStart()
    func fileDownloadStop(error: Error?)
}

class MessageFileModel: MessageModel {

    weak var fileDelegate: MessageFileModelDelegate?

    var fileName: String?
    var fileSize: Int64?
    private var fileURL: URL?

    /// 1. The local original file exists; no download needed
    /// 2. The cached downloaded file exists; no download needed
    /// 3. If the local file does not exist and is not in the cache, a download is needed
    var needDownload: Bool {
        if localFileExists {
            return false
        }
        if fileCacheExists {
            return false
        }
        return true
    }

    /// Firstly use local file if owner is current user
    var localPathURL: URL?
    var localFileExists: Bool {
        guard let localPath = localPathURL?.path else {
            return false
        }
        return FileManager.default.fileExists(atPath: localPath)
    }

    /// Use file cache url
    var fileCacheURL: URL? {
        guard let fileURL = fileURL else {
            return nil
        }
        return ktvCacheService.cacheURL(url: fileURL)
    }

    var fileCacheExists: Bool {
        guard let fileURL = fileURL else {
            return false
        }
        return ktvCacheService.cacheExists(url: fileURL)
    }

    // MARK: - override

    required init(entity: MessageEntity) {
        super.init(entity: entity)
        NotificationCenter.default.addObserver(self, selector: #selector(fileDownloadSuccess), name: .MessageFileDownloadSuccess, object: nil)
    }

    override var quoteText: String {
        let prefix = super.quoteText
        return prefix + "[\("message_tag_file".localized)] " + (fileName ?? "")
    }

    override var cellQuoteText: String {
        let prefix = super.cellQuoteText
        return prefix + "[\("message_tag_file".localized)] " + (fileName ?? "")
    }

    override func updateWithEntity(entity: MessageEntity) {
        super.updateWithEntity(entity: entity)
        fileName = entity.tagExtra?.fileName
        fileSize = entity.tagExtra?.fileSize
        fileURL = URL(string: entity.plaintext)

        if let extra = entity.extra,
           let relativePath = extra.media?.localPath {
            let absolutePath = FileManager.getAbsolutePath(relativePath)
            if !absolutePath.isEmpty {
                localPathURL = URL(fileURLWithPath: absolutePath)
            }
        }
    }

    let CARD_WIDTH = 234.0
    let CARD_HEIGHT = 76.0
    override func calculateLayout() {
        super.calculateLayout()
        layoutModel.containerSize = .init(width: CARD_WIDTH, height: CARD_HEIGHT)
    }

    /// For file messages, BAR can only start when no download is needed (the local file exists)
    override var shouldStartBurn: Bool {
        return !needDownload
    }

    override var debugDescription: String {
        var result = ""
        result += "fileName: \(fileName ?? "")\n"
        result += "fileSize: \(fileSize?.description ?? "")\n"
        result += "localPathURL: \(localPathURL?.absoluteString ?? "")\n"
        result += "fileURL: \(fileURL?.absoluteString ?? "")\n"
        result += "fileCacheURL: \(fileCacheURL?.absoluteString ?? "")\n"
        result += super.debugDescription
        return result
    }

    // MARK: - Download file

    var isDownloading: Bool = false

    func downloadFile() {
        guard let fileURL = fileURL else {
            return
        }

        if ktvCacheService.cacheExists(url: fileURL) {
            return
        }

        ChatILog("File model \(messageID) download file start url: \(fileURL)")
        isDownloading = true
        fileDelegate?.fileDownloadStart()
        ktvCacheService.closePrepare(url: fileURL)
        ktvCacheService.prepare(url: fileURL) { [weak self] cacheURL, error in
            guard let self else { return }
            self.isDownloading = false
            if let error {
                ChatELog("File model \(messageID) download file failed error: \(error)")
                finishDownload(error: error)
            } else {
                ChatILog("File model \(messageID) download file success url: \(String(describing: cacheURL))")
                finishDownload(error: nil)
                // Post notification for download success
                NotificationCenter.default.post(name: .MessageFileDownloadSuccess, object: self)
            }
        }
    }

    func finishDownload(error: Error?) {
        fileDelegate?.fileDownloadStop(error: error)
    }

    @objc private func fileDownloadSuccess(notification: Notification) {
        guard let model = notification.object as? MessageFileModel else {
            return
        }
        if model.messageID == self.messageID {
            return
        }
        if model.fileURL == self.fileURL {
            finishDownload(error: nil)
        }
    }
}
