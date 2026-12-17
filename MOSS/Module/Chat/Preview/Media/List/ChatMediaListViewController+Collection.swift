//
//  ChatMediaListViewController+Collection.swift
//  MOSS
//

import MossClientUI
import JXPhotoBrowser
import MossKit
import UIKit

// MARK: - UICollectionViewDataSource

extension ChatMediaListViewController: UICollectionViewDataSource {
    func numberOfSections(in _: UICollectionView) -> Int {
        return sections.count
    }

    func collectionView(_: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return sections.value(of: section)?.items.count ?? 0
    }

    func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: ChatMediaListCell.cellIdentifier,
            for: indexPath
        ) as? ChatMediaListCell,
              let model = mediaModel(at: indexPath) else {
            return UICollectionViewCell()
        }
        cell.update(model: model)
        return cell
    }

    func collectionView(
        _ collectionView: UICollectionView,
        viewForSupplementaryElementOfKind kind: String,
        at indexPath: IndexPath
    ) -> UICollectionReusableView {
        guard kind == UICollectionView.elementKindSectionHeader,
              let header = collectionView.dequeueReusableSupplementaryView(
                ofKind: kind,
                withReuseIdentifier: ChatMediaListHeaderView.reuseIdentifier,
                for: indexPath
              ) as? ChatMediaListHeaderView,
              let section = sections.value(of: indexPath.section) else {
            return UICollectionReusableView()
        }
        header.update(title: section.title)
        return header
    }

    func mediaModel(at indexPath: IndexPath) -> MessageModel? {
        guard let section = sections.value(of: indexPath.section) else { return nil }
        return section.items.value(of: indexPath.item)
    }
}

// MARK: - UICollectionViewDelegateFlowLayout

extension ChatMediaListViewController: UICollectionViewDelegateFlowLayout {
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        guard scrollView === collectionView,
              scrollView.isDragging || scrollView.isDecelerating else { return }
        // Refresh and viewport restoration can also happen during dragging; defer the check to avoid using the temporary pre-restore offset.
        DispatchQueue.main.async { [weak self] in
            self?.loadMediaNearViewportIfNeeded()
        }
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout _: UICollectionViewLayout,
        sizeForItemAt _: IndexPath
    ) -> CGSize {
        let itemWidth = floor((collectionView.bounds.width - 3.0) / 3.0)
        return .init(width: itemWidth, height: itemWidth)
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard let selectedModel = mediaModel(at: indexPath) else {
            return
        }
        let initialCell = collectionView.cellForItem(at: indexPath) as? ChatMediaListCell
        let previewHistoryLoader = ChatMediaHistoryLoader(
            chatID: selectedModel.chatID,
            chatType: selectedModel.chatType,
            // The List Loader is oldest to newest externally; init parameters follow the message page's newest-to-oldest order.
            initialMessages: Array(mediaHistoryLoader.mediaData.reversed()),
            loadStrategy: .page(limit: 20)
        )
        let config = ChatMediaPreviewViewController.Configuration(
            selectedMessageID: selectedModel.messageID,
            showsAllButton: false,
            mediaHistoryLoader: previewHistoryLoader
        )
        guard let browser = ChatMediaPreviewViewController(config: config) else { return }
        configureMediaTransition(
            for: browser,
            initialCell: initialCell,
            initialMessageID: selectedModel.messageID
        )
        browser.show(method: .push(inNC: navigationController))
    }
}

private extension ChatMediaListViewController {
    func configureMediaTransition(
        for browser: ChatMediaPreviewViewController,
        initialCell: ChatMediaListCell?,
        initialMessageID: String
    ) {
        browser.transitionAnimator = JXPhotoBrowserZoomAnimator(
            previousView: { [weak self, weak browser, weak initialCell] index in
                guard let self,
                      let messageID = browser?.mediaData.value(of: index)?.messageID else {
                    return nil
                }
                if let transitionView = visibleMediaTransitionView(messageID: messageID) {
                    return transitionView
                }
                guard messageID == initialMessageID else { return nil }
                return initialCell?.transitionView(messageID: messageID)
            }
        )
    }

    func visibleMediaTransitionView(messageID: String) -> UIView? {
        return collectionView.visibleCells
            .compactMap { $0 as? ChatMediaListCell }
            .compactMap { $0.transitionView(messageID: messageID) }
            .first
    }
}
