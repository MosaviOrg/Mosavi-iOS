//
//  MomentsPublishViewController+Delegate.swift
//  MOSS
//

import JXPhotoBrowser

extension MomentsPublishViewController: MomentsPublishListViewDelegate {
    func publishListViewDidSelectedAdd() {
        showAddSheet()
    }

    func publishListViewDidSelectedMedia(index: Int) {
        let browser = MomentsPublishMediaPreviewViewController(initIndex: index, mediaData: viewModel.mediaList)
        browser.pageIndex = index
        browser.deleteBlock = { [weak self] index in
            guard let self else { return }
            // Remove from viewModel and list view
            viewModel.removeAsset(at: index)
            listView.reloadData()
        }
//        browser.transitionAnimator = JXPhotoBrowserZoomAnimator(
//            previousView: { [weak self] index in
//                guard let self else { return nil }
//                // find the cell with the given index
//                if let imageCell = listView.findImageCell(at: index) {
//                    return imageCell.imageView
//                } else if let videoCell = listView.findVideoCell() {
//                    return videoCell.coverImageView
//                }
//                return nil
//            })
        navigationController?.pushViewController(browser, animated: true)
    }
}
