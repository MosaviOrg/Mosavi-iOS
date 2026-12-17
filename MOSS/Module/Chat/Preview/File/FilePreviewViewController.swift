//
//  FilePreviewViewController.swift
//  MOSS
//

import MossClientUI
import UIKit
import QuickLook
import MossKit

class FilePreviewViewController: BaseViewController {

    class PreviewItem: NSObject, QLPreviewItem {
        var url: URL?
        var title: String?

        init(url: URL?, title: String?) {
            self.url = url
            self.title = title
        }

        var previewItemURL: URL? {
            return self.url
        }

        var previewItemTitle: String? {
            return self.title
        }
    }

    let fileName: String?
    let fileURL: URL?

    private var previewController: QLPreviewController!

    init(fileName: String?, fileURL: URL?) {
        self.fileName = fileName
        self.fileURL = fileURL
        super.init(nibName: nil, bundle: nil)
    }

    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .bgColorPage
        title = fileName

        // Add share button
        navigationItem.setRightBarButton(UIBarButtonItem(customView: moreButton), animated: false)
        
        // Configure QLPreviewController
        previewController = QLPreviewController()
        previewController.dataSource = self
        previewController.view.frame = view.bounds
        addChild(previewController)
        view.addSubview(previewController.view)
        previewController.didMove(toParent: self)

        // Preview the file
        previewController.reloadData()
    }
    
    @objc func shareButtonTapped(sender: UIButton) {
        guard let fileURL = fileURL else { return }

        let fileManager = FileManager.default
        let tempDirectory = fileManager.temporaryDirectory
        let filePreviewDirectory = tempDirectory.appendingPathComponent("FilePreview")
        try? fileManager.createDirectory(at: filePreviewDirectory, withIntermediateDirectories: true)

        let fileName = self.fileName ?? fileURL.lastPathComponent
        let destinationURL = filePreviewDirectory.appendingPathComponent(fileName)

        do {
            // create a link to file
            if fileManager.fileExists(atPath: destinationURL.path) {
                try fileManager.removeItem(at: destinationURL)
            }
            try fileManager.linkItem(at: fileURL, to: destinationURL)
        } catch {
            ChatELog("FilePreview failed to create file link: \(error)")
            return
        }

        let activityViewController = UIActivityViewController(activityItems: [destinationURL], applicationActivities: nil)
        activityViewController.popoverPresentationController?.sourceView = sender
        activityViewController.popoverPresentationController?.sourceRect = sender.bounds
        present(activityViewController, animated: true, completion: nil)
    }
    
    lazy var moreButton: CustomButton = {
        let button = CustomButton()
        button.image = .moreBlack24
        button.addTarget(self, action: #selector(shareButtonTapped), for: .touchUpInside)
        return button
    }()
}

extension FilePreviewViewController: QLPreviewControllerDataSource {
    func numberOfPreviewItems(in controller: QLPreviewController) -> Int {
        return 1
    }

    func previewController(
        _ controller: QLPreviewController,
        previewItemAt index: Int
    ) -> any QLPreviewItem {
        let item = PreviewItem(url: fileURL, title: fileName)
        return item
    }
}

extension FilePreviewViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorPage
    }
}
