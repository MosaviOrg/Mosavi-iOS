//
//  ChatMediaPreviewViewController+Action.swift
//  MOSS
//

import MossClientUI
import SDWebImage
import MossClientNet
import MossKit

extension ChatMediaPreviewViewController {
    @objc func allButtonAction() {
        guard let model = mediaData.value(of: pageIndex) else { return }
        pauseCurrentVideoIfNeeded()
        let listViewController = ChatMediaListViewController(
            chatID: model.chatID,
            chatType: model.chatType,
            // Preview is ordered oldest to newest externally; the Loader init parameters keep the message page's newest-to-oldest order.
            initialMessages: Array(mediaData.reversed()),
            initialMessageID: model.messageID
        )
        navigationController?.pushViewController(listViewController, animated: true)
    }

    @objc func downloadButtonAction() {
        guard let model = mediaData.value(of: pageIndex) else { return }
        let previewImage = (currentCell as? PhotoBrowserImageCell)?.imageView.image
        handleSaveMedia(model: model, previewImage: previewImage)
    }

    func showLongPressMenu(model: MessageModel, previewImage: UIImage?) {
        if model.messageType == .video,
           let videoCell = currentCell as? PhotoBrowserVideoCell {
            videoCell.playOrPauseVideo(play: false)
        }

        MSSheet.showSheetWithoutTitle(from: self) { sheet in
            sheet.addItemView(title: "image_preview_save_photo".localized) { [weak self] in
                self?.handleSaveMedia(model: model, previewImage: previewImage)
            }
            if previewImage?.containsQRCode() == true {
                sheet.addItemView(
                    title: "image_preview_qr_code".localized,
                    dismissAnimated: false
                ) { [weak self] in
                    self?.handleQRCode(previewImage: previewImage)
                }
            }
            sheet.addItemView(
                title: "chat_message_menu_forward".localized,
                dismissAnimated: false
            ) { [weak self] in
                self?.handleForwardMedia(model: model)
            }
            sheet.addSeparatorView()
            sheet.addCancelItemView()
        }
    }

    private func handleSaveMedia(model: MessageModel, previewImage: UIImage?) {
        if let imageModel = model as? MessageImageModel {
            handleSaveImage(model: imageModel, previewImage: previewImage)
        } else if let videoModel = model as? MessageVideoModel {
            handleSaveVideo(model: videoModel)
        }
    }

    private func handleQRCode(previewImage: UIImage?) {
        guard let qrCodeContent = previewImage?.qrCodeContent() else {
            return
        }
        QRCodeServiceInstance()?.handleQRCodeContent(content: qrCodeContent)
    }

    private func handleSaveImage(model: MessageImageModel, previewImage: UIImage?) {
        if model.localFileExists, let localPathURL = model.localPathURL {
            saveImageToAlbum(imagePath: localPathURL.path)
        } else if model.imageCacheExists, let imageCachePath = model.imageCachePath {
            saveImageToAlbum(imagePath: imageCachePath)
        } else if let previewImage {
            saveImageToAlbum(image: previewImage)
        }
    }

    private func handleSaveVideo(model: MessageVideoModel) {
        pauseCurrentVideoIfNeeded()
        if let encryptedModel = model as? EncryptedVideoMessageModel {
            downloadEncryptedVideo(model: encryptedModel)
        } else if model.localFileExists, let localPathURL = model.localPathURL {
            // Save video if local video cache exists
            saveVideoToAlbum(cacheURL: localPathURL)
        } else if let videoURL = model.remoteVideoURL {
            // Network must reachable
            guard NetworkTool.isReachability(showToast: true) else {
                return
            }
            // Otherwise download server video
            guard downloadView == nil else {
                return
            }
            let progressView = VideoCacheView()
            let controller = VideoCacheDownloadController()
            progressView.delegate = self
            downloadView = progressView
            downloadController = controller
            progressView.showInView(view: view)

            controller.startKTVCache(videoURL: videoURL) { [weak self] loadedLength, totalLength in
                self?.downloadView?.updateProgress(loadedLength: loadedLength, totalLength: totalLength)
            } completion: { [weak self] videoURL, cacheURL, error in
                self?.videoCacheCompltion(videoURL: videoURL, cacheURL: cacheURL, error: error)
            }
        }
    }

    private func pauseCurrentVideoIfNeeded() {
        guard let videoCell = currentCell as? PhotoBrowserVideoCell else {
            return
        }
        // Pause playback before leaving the current preview interaction or saving the video; the player resources are still retained by the current cell.
        videoCell.playOrPauseVideo(play: false)
    }

    private func handleForwardMedia(model: MessageModel) {
        if model.isBARMessage, AppSettings.Chat.enableBARMessageForward == false {
            MSAlert.showToast(title: "chat_disappear_msg_forward_not_supported_toast".localized)
            return
        }
        forwardService?.presentMessageForwardPage(messageID: model.messageID)
    }

    @objc func originalButtonAction() {
        guard let imageModel = mediaData.value(of: pageIndex) as? MessageImageModel else {
            return
        }
        if let encryptedModel = imageModel as? EncryptedImageMessageModel {
            handleEncryptedOriginalImage(model: encryptedModel)
            return
        }
        handleOriginalImage(model: imageModel)
    }

    private func handleEncryptedOriginalImage(model: EncryptedImageMessageModel) {
        if model.imageCacheExists {
            reloadData()
            reloadButton()
            return
        }
        // Network must reachable
        guard NetworkTool.isReachability(showToast: true) else {
            return
        }
        originalAlert = MSAlert(with: .loadingConfig.setFrom(self).setTitle("universal_loading".localized).setTapToDismiss(true))
        originalAlert?.presentAlert()
        loadEncryptedOriginalImage(model: model) { [weak self] image, error in
            guard let self else { return }
            self.originalAlert?.dismissAlert()
            if image != nil && error == nil {
                self.reloadData()
                self.reloadButton()
            } else {
                MSAlert.showNetworkErrorToast()
                ChatELog("MediaPreview download encrypted original image error: \(String(describing: error))")
            }
        }
    }

    private func handleOriginalImage(model imageModel: MessageImageModel) {
        if imageModel.imageCacheExists {
            reloadData()
            return
        }
        // Network must reachable
        guard NetworkTool.isReachability(showToast: true) else {
            return
        }
        originalAlert = MSAlert(with: .loadingConfig.setFrom(self).setTitle("universal_loading".localized).setTapToDismiss(true))
        originalAlert?.presentAlert()
        let imageURL = imageModel.originalImageURL
        SDWebImageManager.shared.loadImage(
            with: imageURL,
            progress: nil
        ) { [weak self] _, _, error, _, finished, url in
            guard let self else { return }
            self.originalAlert?.dismissAlert()
            guard imageURL == url else {
                return
            }
            if error == nil && finished {
                self.reloadData()
                self.reloadButton()
            } else {
                MSAlert.showNetworkErrorToast()
                ChatELog("MediaPreview download original image error: \(String(describing: error))")
            }
        }
    }

    /// Encrypted original-image downloads are handed to SDWebImage, and the decrypted plaintext data goes into the SD cache.
    private func loadEncryptedOriginalImage(
        model: EncryptedImageMessageModel,
        completion: @escaping (UIImage?, Error?) -> Void
    ) {
        guard let imageURL = model.encryptedOriginalImageURL,
              let context = model.encryptedOriginalImageContext else {
            completion(nil, EncryptedMessageError.invalidPath)
            return
        }
        SDWebImageManager.shared.loadImage(
            with: imageURL,
            options: [.retryFailed, .waitStoreCache],
            context: context,
            progress: nil
        ) { image, _, error, _, finished, url in
            guard finished, url == imageURL else {
                return
            }
            completion(image, error)
        }
    }

    /// Encrypted video downloads reuse the KTV ciphertext cache first, then decrypt and save to the photo library.
    private func downloadEncryptedVideo(model: EncryptedVideoMessageModel) {
        guard let source = model.encryptedSource else {
            return
        }
        let decryptedCacheURL = EncryptedRemoteDownloadService.shared.cachedFileURL(source: source)
        if FileManager.default.fileExists(atPath: decryptedCacheURL.path) {
            saveVideoToAlbum(cacheURL: decryptedCacheURL)
            return
        }
        guard NetworkTool.isReachability(showToast: true) else {
            return
        }
        guard downloadView == nil else {
            return
        }

        let progressView = VideoCacheView()
        let controller = VideoCacheDownloadController()
        progressView.delegate = self
        downloadView = progressView
        downloadController = controller
        progressView.showInView(view: view)

        controller.startAsyncCache { progressBlock in
            try await EncryptedRemoteDownloadService.shared.downloadVideo(source: source, progressBlock: progressBlock)
        } progress: { [weak self] loadedLength, totalLength in
            self?.downloadView?.updateProgress(loadedLength: loadedLength, totalLength: totalLength)
        } completion: { [weak self] videoURL, error in
            guard let self else {
                return
            }
            closeDownloadView()
            if let videoURL {
                saveVideoToAlbum(cacheURL: videoURL)
            } else if let error {
                error.showApiErrorToast()
                ChatELog("MediaPreview download encrypted video failed: \(error)")
            }
        }
    }
}
