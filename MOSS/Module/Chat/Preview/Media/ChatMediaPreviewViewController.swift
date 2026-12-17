//
//  ChatMediaPreviewViewController.swift
//  MOSS
//

import MossClientUI
import JXPhotoBrowser
import MossClientNet
import MossKit
import SDWebImage
import UIKit

class ChatMediaPreviewViewController: MSPhotoBrowser {

    struct Configuration {
        let selectedMessageID: String
        let silentPlay: Bool
        let showsAllButton: Bool
        let mediaHistoryLoader: ChatMediaHistoryLoader

        init(
            selectedMessageID: String,
            silentPlay: Bool = false,
            showsAllButton: Bool = true,
            mediaHistoryLoader: ChatMediaHistoryLoader
        ) {
            self.selectedMessageID = selectedMessageID
            self.silentPlay = silentPlay
            self.showsAllButton = showsAllButton
            self.mediaHistoryLoader = mediaHistoryLoader
        }
    }

    let config: Configuration
    var mediaData: [MessageModel] {
        return config.mediaHistoryLoader.mediaData
    }

    /// Reuse encrypted video player resources within one preview session so repeated cell reloads do not trigger duplicate downloads.
    var encryptedVideoStreamingItems: [String: EncryptedStreamingPlayerItem] = [:]
    weak var currentCell: JXPhotoBrowserCell?
    var showOriginal: Bool = false {
        didSet {
            updateUI()
        }
    }

    init?(config: Configuration) {
        let mediaData = config.mediaHistoryLoader.mediaData
        guard let selectedIndex = mediaData.firstIndex(where: { $0.messageID == config.selectedMessageID }) else {
            return nil
        }
        self.config = config
        super.init()
        pageIndex = selectedIndex
        setupBrowser()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        closeEncryptedVideoStreamingItems()
        // Image memory release
        SDImageCache.shared.clearMemory()
        ChatILog("ChatMediaPreviewViewController deinit")
    }

    override func viewDidLoad() {
        setupSubviews()
        updateUI()
        super.viewDidLoad()
        self.playInitVideo()
        loadMediaIfNeeded(currentIndex: pageIndex)
    }

    private func playInitVideo() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) { [weak self] in
            guard let self else { return }
            if let videoCell = currentCell as? PhotoBrowserVideoCell {
                videoCell.playOrPauseVideo(play: true)
            }
        }
    }

    // MARK: - Subview

    var downloadView: VideoCacheView?
    var downloadController: VideoCacheDownloadController?
    var originalAlert: MSAlert?

    lazy var allButton: CustomButton = {
        let button = CustomButton()
        button.image = .mediaPreviewAll
        button.backgroundColor = .black50
        button.layer.cornerRadius = 4.0
        button.addTarget(self, action: #selector(allButtonAction), for: .touchUpInside)
        return button
    }()

    lazy var downloadButton: CustomButton = {
        let button = CustomButton()
        button.image = .mediaPreviewDownload
        button.backgroundColor = .black50
        button.layer.cornerRadius = 4.0
        button.addTarget(self, action: #selector(downloadButtonAction), for: .touchUpInside)
        return button
    }()

    lazy var originalButton: UIButton = {
        var config = UIButton.Configuration.plain()
        config.contentInsets = .init(top: 0, leading: 2, bottom: 0, trailing: 4)
        config.imagePlacement = .leading
        config.imagePadding = 2.0
        config.image = .mediaPreview
        let attributes = AttributeContainer([
            .font: UIFont.pingFangRegular(ofSize: .titleMedium),
            .foregroundColor: UIColor.brand7
        ])
        config.attributedTitle = AttributedString("image_preview_full_photo".localized, attributes: attributes)
        let button = UIButton(configuration: config)
        button.backgroundColor = .black50
        button.layer.cornerRadius = 4.0
        button.addTarget(self, action: #selector(originalButtonAction), for: .touchUpInside)
        return button
    }()
}
