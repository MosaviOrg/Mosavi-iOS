//
//  ChatMediaPreviewViewController+Browser.swift
//  MOSS
//

import MossClientUI
import JXPhotoBrowser
import MossKit
import SDWebImage
import UIKit

extension ChatMediaPreviewViewController {

    func setupBrowser() {
        numberOfItems = { [weak self] in
            guard let self else {
                return 0
            }
            return mediaData.count
        }
        cellClassAtIndex = { [weak self] index in
            guard let self else {
                return JXPhotoBrowserImageCell.self
            }
            return cellClassAtIndex(index: index)
        }
        reloadCellAtIndex = { [weak self] context in
            guard let self else {
                return
            }
            reloadCellAtIndex(context: context)
        }
        didChangedPageIndex = { [weak self] index in
            self?.loadMediaIfNeeded(currentIndex: index)
        }
        cellWillDisappear = { [weak self] cell, _ in
            self?.mediaCellWillDisappear(cell: cell)
        }
        cellWillAppear = { [weak self] cell, _ in
            self?.currentCell = cell
        }
        cellDidAppear = { [weak self] _, index in
            self?.mediaCellDidAppear(index: index)
        }
    }

    private func cellClassAtIndex(index: Int) -> JXPhotoBrowserImageCell.Type {
        guard let model = mediaData.value(of: index) else {
            return JXPhotoBrowserImageCell.self
        }
        if model.messageType.isImageLike {
            return PhotoBrowserImageCell.self
        }
        if model.messageType.isVideoLike {
            return PhotoBrowserVideoCell.self
        }
        return JXPhotoBrowserImageCell.self
    }

    private func reloadCellAtIndex(context: ReloadCellContext) {
        let index = context.index
        let browserCell = context.cell as? JXPhotoBrowserImageCell
        if let imageModel = mediaData.value(of: index) as? MessageImageModel,
           let imageCell = browserCell as? PhotoBrowserImageCell {
            reloadImageCell(cell: imageCell, imageModel: imageModel)
            imageCell.cellPanChangeBlock = { [weak self] dismiss in
                self?.updateButtonStatus(isHidden: dismiss)
            }
            imageCell.customLongPressAction = { [weak self, weak imageCell] in
                self?.showLongPressMenu(model: imageModel, previewImage: imageCell?.imageView.image)
            }
        } else if let videoModel = mediaData.value(of: index) as? MessageVideoModel,
                  let videoCell = browserCell as? PhotoBrowserVideoCell {
            reloadVideoCell(cell: videoCell, videoModel: videoModel, context: context)
            videoCell.cellPanChangeBlock = { [weak self] dismiss in
                self?.updateButtonStatus(isHidden: dismiss)
            }
            videoCell.customLongPressAction = { [weak self] in
                self?.showLongPressMenu(model: videoModel, previewImage: nil)
            }
        }
    }

    private func reloadImageCell(cell: PhotoBrowserImageCell, imageModel: MessageImageModel) {
        if let encryptedModel = imageModel as? EncryptedImageMessageModel {
            reloadEncryptedImageCell(cell: cell, imageModel: encryptedModel)
        } else if imageModel.localFileExists, let localPathURL = imageModel.localPathURL {
            let image = UIImage(contentsOfFile: localPathURL.path)
            cell.imageView.sd_setImage(with: localPathURL, placeholderImage: image)
        } else if imageModel.imageCacheExists, let imageCachePath = imageModel.imageCachePath {
            let image = UIImage(contentsOfFile: imageCachePath)
            cell.imageView.sd_setImage(with: imageModel.originalImageURL, placeholderImage: image)
        } else if imageModel.thumbCacheExists, let thumbCachePath = imageModel.thumbCachePath {
            let image = UIImage(contentsOfFile: thumbCachePath)
            cell.imageView.sd_setImage(with: imageModel.thumbImageURL, placeholderImage: image)
        } else {
            cell.imageView.sd_setImage(with: imageModel.thumbImageURL)
        }
    }

    private func reloadVideoCell(
        cell: PhotoBrowserVideoCell,
        videoModel: MessageVideoModel,
        context: ReloadCellContext
    ) {
        if let encryptedModel = videoModel as? EncryptedVideoMessageModel {
            reloadEncryptedVideoCell(cell: cell, videoModel: encryptedModel, context: context)
            return
        }
        if videoModel.videoCoverCacheExists,
           let videoCoverCachePathURL = videoModel.videoCoverCachePathURL {
            cell.imageView.sd_setImage(with: videoCoverCachePathURL)
        } else if let coverURL = videoModel.coverDisplayURL {
            cell.imageView.sd_setImage(with: coverURL)
        } else {
            // local cover cache did not exist
            // Must set a empty image for ImageCell pan dismiss cell
            cell.imageView.image = UIImage()
        }
        cell.videoSize = .init(width: videoModel.videoWidth, height: videoModel.videoHeight)

        // Only the current page triggers video loading, to avoid preloading videos on other pages
        if context.index != context.currentIndex {
            return
        }

        cell.updateVideo(
            localVideoPathURL: videoModel.localPathURL,
            videoURL: videoModel.remoteVideoURL,
            silentPlay: config.silentPlay
        )
    }

    private func mediaCellWillDisappear(cell: JXPhotoBrowserCell) {
        if let videoCell = cell as? PhotoBrowserVideoCell {
            videoCell.cellWillDisappear()
        }
    }

    private func mediaCellDidAppear(index: Int) {
        trimEncryptedVideoStreamingItems(around: index)
        reloadButton(index: index)
    }
}
