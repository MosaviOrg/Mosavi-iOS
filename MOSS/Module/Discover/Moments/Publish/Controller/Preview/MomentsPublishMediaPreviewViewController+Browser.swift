//
//  MomentsPublishMediaPreviewViewController+Browser.swift
//  MOSS
//

import MossClientUI
import JXPhotoBrowser
import SDWebImage

extension MomentsPublishMediaPreviewViewController {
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
        cellWillAppear = { [weak self] cell, _ in
            self?.currentCell = cell
        }
        cellDidAppear = { [weak self] cell, index in
            self?.mediaCellDidAppear(cell: cell, index: index)
        }
    }

    private func cellClassAtIndex(index: Int) -> JXPhotoBrowserImageCell.Type {
        let mediaItem = mediaData.value(of: index)
        switch mediaItem?.asset.mediaType {
        case .photo:
            return PhotoBrowserImageCell.self
        case .video:
            return MomentsPublishVideoPreviewCell.self
        default:
            return JXPhotoBrowserImageCell.self
        }
    }

    private func reloadCellAtIndex(context: ReloadCellContext) {
        guard let item = mediaData.value(of: context.index) else {
            return
        }
        if let imageCell = context.cell as? PhotoBrowserImageCell {
            reloadImageCell(cell: imageCell, item: item)
        } else if let videoCell = context.cell as? MomentsPublishVideoPreviewCell {
            reloadVideoCell(cell: videoCell, item: item)
        }
    }

    private func reloadImageCell(
        cell: PhotoBrowserImageCell,
        item: MomentsPublishViewModel.Media
    ) {
        cell.disableAllGesture = true
        cell.setupDefaultPreviewMenu(handleQRCodeContent: { content in
            QRCodeServiceInstance()?.handleQRCodeContent(content: content)
        })
        let previewURL = item.asset.url
        cell.imageView.sd_setImage(with: previewURL)
    }

    private func reloadVideoCell(
        cell: MomentsPublishVideoPreviewCell,
        item: MomentsPublishViewModel.Media
    ) {
        cell.disableAllGesture = true
        let videoURL = item.asset.url
        cell.updateVideo(localVideoPathURL: videoURL, videoURL: nil)
        cell.videoSize = item.size
    }

    private func mediaCellDidAppear(cell: JXPhotoBrowserCell?, index: Int) {
        titleLabel.text = "\(index + 1)/\(mediaData.count)"
    }
}
