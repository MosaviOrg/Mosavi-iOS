//
//  SettingsFeedbackViewController+Action.swift
//  MOSS
//

import MossClientUI
import MossClientCore
import AVFoundation
import AVKit

extension SettingsFeedbackViewController {

    // MARK: - Image

    func showFullScreenImage(_ image: UIImage) {
        let imageVC = PreviewImageViewController()
        imageVC.image = image
        imageVC.modalPresentationStyle = .fullScreen
        self.present(imageVC, animated: false)
    }

    func processImage(_ image: UIImage) {
        // Save the image to the temp directory
        if let imageData = image.pngData() {
            let tempDirectory = FileManager.default.temporaryDirectory
            selectedFileURL = tempDirectory.appendingPathComponent("selectedImage.png")

            do {
                try imageData.write(to: selectedFileURL!)
                // Show the image thumbnail
                thumbnailView.image = image
                thumbnailView.isHidden = false
                closeButton.isHidden = false
                addButton.isHidden = true
                selectedImage = image
            } catch {
                MSLogger.error("Feedback service saving picture failed: \(error)")
            }
        }
    }

    // MARK: - Video

    func showFullScreenVideo(_ videoURL: URL) {
        let player = AVPlayer(url: videoURL)
        let playerVC = AVPlayerViewController()
        playerVC.player = player
        playerVC.modalPresentationStyle = .fullScreen

        self.present(playerVC, animated: true) {
            player.play()
        }
    }

    func processVideo(_ videoURL: URL) {
        // Generate the video thumbnail
        let asset = AVAsset(url: videoURL)
        let imageGenerator = AVAssetImageGenerator(asset: asset)
        // Get the thumbnail at the first second of the video
        let time = CMTime(seconds: 1, preferredTimescale: 60)
        imageGenerator.generateCGImagesAsynchronously(forTimes: [NSValue(time: time)]) { _, image, _, _, error in
            if let image = image, error == nil {
                DispatchQueue.main.async {
                    self.thumbnailView.image = UIImage(cgImage: image)
                    self.thumbnailView.isHidden = false
                    self.closeButton.isHidden = false
                    self.addButton.isHidden = true
                    self.selectedFileURL = videoURL
                }
            } else {
                MSLogger.error("Generate thumbnail of video failed: \(String(describing: error))")
            }
        }
    }

    // MARK: - Util

    func openAlbum() {
        var config = PhotoSelectSheetViewController.Configuration.default()
        config.fromViewController = self
        config.enableTakePhoto = true
        config.enableAlbum = true
        config.enableAlbumVideo = true

        let sheetVC = PhotoSelectSheetViewController(config: config)
        sheetVC.delegate = self
        self.sheetVC = sheetVC
        self.present(sheetVC, animated: true)
    }

    func sendFeedback() async {
        let loadingView = MSAlert.loadingToast(from: self)
        loadingView.presentAlert()

        // Upload image or video
        var uploadedFileURL: URL?
        if let selectedFileURL {
            uploadedFileURL = await service.uploadAsset(selectedFileURL)
            guard uploadedFileURL != nil else {
                loadingView.dismissAlert()
                MSAlert.showToast(title: "upload_crop_failed".localized)
                return
            }
        }

        var err: Error?
        do {
            try await service.sendFeedback(
                keyPair: keyPair,
                content: inputText,
                uploadedFileURL: uploadedFileURL
            )
        } catch {
            MSLogger.error("SettingsFeedbackViewController sendFeedback result failed: \(error)")
            err = error
        }

        loadingView.dismissAlert()

        DispatchQueue.main.async { [self] in
            if let err {
                let apiCode = err.mossApiCode
                switch apiCode {
                case .feedbackLimit:
                    // Returned code=4803 means the daily feedback submission limit was reached (currently 5 per day)
                    MSAlert.showSingleAlert(title: "settings_feedback_limit_popup".localized, actionTitle: "universal_ok_button".localized)
                default:
                    err.showApiErrorToast()
                }
            } else {
                if let nav = self.navigationController {
                    let vc = SettingsFeedbackSuccessViewController()
                    nav.pushViewController(vc, animated: true)
                } else {
                    MSAlert.showSingleAlert(
                        title: "settings_feedback_submitted_successfully_tip_title".localized
                    ) { [weak self] in
                        self?.dismiss()
                    }
                }
            }
        }
    }
}
