//
//  ChatMediaPreviewViewController+Download.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import Foundation
import MossKit

extension ChatMediaPreviewViewController {

    func saveImageToAlbum(imagePath: String) {
        let topVC = Responder.topViewController
        UIImage.saveLocalImageToPhotosAlbum(imageFilePath: imagePath) { succeed, error in
            if succeed == false || error != nil {
                MSAlert.showSaveFailedToast(from: topVC)
                ChatELog("MediaPreview save image error: \(String(describing: error))")
            } else {
                MSAlert.showSaveSuccessToast(from: topVC)
            }
        }
    }

    func saveImageToAlbum(image: UIImage) {
        let topVC = Responder.topViewController
        UIImage.saveImageToPhotosAlbum(image: image) { succeed, error in
            if succeed == false || error != nil {
                MSAlert.showSaveFailedToast(from: topVC)
                ChatELog("MediaPreview save image error: \(String(describing: error))")
            } else {
                MSAlert.showSaveSuccessToast(from: topVC)
            }
        }
    }

    func saveVideoToAlbum(cacheURL: URL?) {
        if UIDevice.isMac, let url = cacheURL {
            url.saveToMac()
            return
        }
        // Save cache to album
        if let path = cacheURL?.path {
            UISaveVideoAtPathToSavedPhotosAlbum(path, self, #selector(handleVideoSave(_:didCompleteWithError:context:)), nil)
        }
    }

    @objc private func handleVideoSave(_ videoPath: String, didCompleteWithError error: Error?, context: UnsafeRawPointer) {
        closeDownloadView()
        if let error = error {
            MSAlert.showSaveFailedToast()
            ChatELog("Video save didCompleteWithError: \(error)")
        } else {
            MSAlert.showSaveSuccessToast()
            ChatILog("Video save didCompleteWithError success")
        }
    }

    func closeDownloadView() {
        downloadController?.cancel()
        downloadController = nil
        downloadView?.removeFromSuperview()
        downloadView = nil
    }
}

extension ChatMediaPreviewViewController: VideoCacheViewDelegate {

    func cacheViewDidClose() {
        closeDownloadView()
    }

    func videoCacheCompltion(videoURL: URL, cacheURL: URL?, error: Error?) {
        guard error == nil else {
            closeDownloadView()
            MSAlert.showNetworkErrorToast()
            return
        }
        guard let cacheURL else {
            closeDownloadView()
            MSAlert.showSaveFailedToast()
            return
        }
        saveVideoToAlbum(cacheURL: cacheURL)
        // Save cacheURL to ``MessageEntity`` DB
        guard let videoModel = mediaData.value(of: pageIndex) as? MessageVideoModel else {
            return
        }
        guard videoModel.remoteVideoURL == videoURL else {
            return
        }
        guard FileManager.default.fileExists(atPath: cacheURL.path) else {
            return
        }
        let relativePath = FileManager.getRelativePath(cacheURL.path)
        let mediaExtra = MessageMediaExtra(isCompressed: false, isUploaded: false, localPath: relativePath)
        let extra = MessageExtra(media: mediaExtra)
        if let messageEntity = MessageOpr.shared.find(id: videoModel.messageID) {
            let newExtra = messageEntity.extra?.merge(extra)
            try? MessageOpr.shared.updateExtra(id: videoModel.messageID, extra: newExtra)
        }
    }
}
