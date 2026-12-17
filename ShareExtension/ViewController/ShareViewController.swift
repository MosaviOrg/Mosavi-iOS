//
//  ShareViewController.swift
//  ShareExtension
//

import SnapKit
import MossClientCore
import UIKit

class ShareViewController: UIViewController {
    let appGroupIdentifier = GROUP_NAME
    let limitConfig = extensionService.sharedConfig

    // Create a DispatchGroup to track async tasks
    let dispatchGroup = DispatchGroup()

    var viewModel: ShareViewModel = ShareViewModel()
    var media: [SharedMedia] { viewModel.media }
    var fileURLs: [URL] { viewModel.fileURLs }
    var website: SharedWebsite? { viewModel.website }

    var sharedImages: [String] = []
    var sharedVideos: [String] = []
    var sharedURLs: [String] = []
    var sharedTexts: [String] = []
    var sharedFiles: [String] = []
    var sharedFileNames: [String] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        MSLogger.setupAppGroupLogging()

        do {
            try handleContext()
        } catch {
            switch error {
            case SharedError.fileCountOverLimit:
                showFileCountOverLimitAlert()
            default:
                self.dismissView(with: error)
            }
        }
    }

    func observeHandleAttachment() {
        // Show the thumbnail page after all async tasks complete
        dispatchGroup.notify(queue: .main) { [weak self] in
            guard let self else { return }
            if isFileSizeOverLimit() {
                showFileSizeOverLimitAlert()
            }
            setupContentView()
        }
    }

    func setupContentView() {
        let contentView = ShareExtensionView(viewModel: viewModel)
        contentView.delegate = self
        self.view.addSubview(contentView)
    }

    func isFileSizeOverLimit() -> Bool {
        for item in media {
            let size = FileManager.getFileSize(item.url) ?? 0
            let fileSizeInMB = Double(size) / (1024 * 1024)
            switch item.type {
            case .video:
                if Int(fileSizeInMB) > limitConfig.maxMbOfMsgVideo {
                    return true
                }

            case .image:
                if Int(fileSizeInMB) > limitConfig.maxMbOfMsgImage {
                    return true
                }
            }
        }

        for url in fileURLs {
            let size = FileManager.getFileSize(url) ?? 0
            let fileSizeInMB = Double(size) / (1024 * 1024)
            if Int(fileSizeInMB) > limitConfig.maxMbOfMsgFile {
                return true
            }
        }
        return false
    }

    /// Key is name, value is count
    var fileNameMap: [String: Int] = [:]
    /// Appends a sequence number to the file name to avoid errors when copying files with duplicate names
    func newFileName(_ name: String) -> String {
        let url = URL(fileURLWithPath: name)
        let baseName = url.deletingPathExtension().lastPathComponent
        let ext = url.pathExtension.isEmpty ? "" : ".\(url.pathExtension)"

        let key = url.lastPathComponent
        let nameCount = fileNameMap[key] ?? 0
        fileNameMap[key] = nameCount + 1

        if nameCount == 0 {
            return "\(baseName)\(ext)"
        } else {
            return "\(baseName)_\(nameCount)\(ext)"
        }
    }
}
