//
//  ChatMediaListViewController+Data.swift
//  MOSS
//

import UIKit

extension ChatMediaListViewController {

    func loadInitialDataIfNeeded() {
        // The oldest group in the Preview snapshot may be incomplete; fill it before displaying and positioning.
        // Otherwise boundary preloading after entering the page would insert media at the head of the already displayed group and make the grid jump.
        mediaHistoryLoader.loadOlderMedia { [weak self] _ in
            guard let self else { return }
            reloadSections()
            scrollToInitialPosition()
            loadMediaNearViewportIfNeeded()
        }
    }

    func reloadSections() {
        sections = ChatMediaListSection.makeSections(from: mediaHistoryLoader.mediaData)
        collectionView.reloadData()
        collectionView.layoutIfNeeded()
        emptyLabel.isHidden = !sections.isEmpty || mediaHistoryLoader.isLoading
    }

    func reloadSectionsPreservingViewport() {
        let anchor = viewportAnchor()
        reloadSections()
        restoreViewport(using: anchor)
    }

    /// Trigger paging by the distance from the viewport to either end of the content, without relying on UIKit issuing prefetch callbacks for particular cells.
    func loadMediaNearViewportIfNeeded() {
        guard viewIfLoaded?.window != nil,
              !sections.isEmpty,
              collectionView.bounds.width > 0,
              collectionView.bounds.height > 0 else { return }

        // Consistent with the three-column grid, load about two rows ahead; insets count toward the valid scroll range.
        let rowHeight = floor((collectionView.bounds.width - 3.0) / 3.0) + 1.0
        let preloadDistance = rowHeight * 2.0
        let minimumOffsetY = -collectionView.adjustedContentInset.top
        let maximumOffsetY = max(
            minimumOffsetY,
            collectionView.contentSize.height - collectionView.bounds.height
                + collectionView.adjustedContentInset.bottom
        )
        let offsetY = collectionView.contentOffset.y
        if offsetY - minimumOffsetY <= preloadDistance {
            loadOlderMediaIfNeeded()
        }
        if maximumOffsetY - offsetY <= preloadDistance {
            loadNewerMediaIfNeeded()
        }
    }

    func loadOlderMediaIfNeeded() {
        guard !mediaHistoryLoader.isLoadingOlder, !mediaHistoryLoader.reachedOldest else { return }
        mediaHistoryLoader.loadOlderMedia { [weak self] models in
            guard let self else { return }
            if !models.isEmpty {
                reloadSectionsPreservingViewport()
            }
            // After filling sparse groups the viewport may still be near the boundary; keep checking after the viewport is restored until it leaves the threshold or reaches the end.
            loadMediaNearViewportIfNeeded()
        }
    }

    func loadNewerMediaIfNeeded() {
        guard !mediaHistoryLoader.isLoadingNewer, !mediaHistoryLoader.reachedNewest else { return }
        mediaHistoryLoader.loadNewerMedia { [weak self] models in
            guard let self else { return }
            if !models.isEmpty {
                reloadSections()
            }
            loadMediaNearViewportIfNeeded()
        }
    }
}

private extension ChatMediaListViewController {
    /// Viewport anchor captured before `reloadData()`.
    /// Loading older data inserts sections above existing content; record one visible message and its on-screen position,
    /// then find the same message after reload so what the user sees stays in place.
    struct ViewportAnchor {
        /// Stable message ID of the anchor cell; do not use IndexPath, which changes as data is inserted.
        let messageID: String
        /// Distance from the anchor cell's top to the top of the visible area; negative means the cell's top has scrolled off screen.
        let offsetFromVisibleTop: CGFloat
    }

    /// Picks the cell at the top-left of the visible area as the anchor and records its relative position on screen.
    func viewportAnchor() -> ViewportAnchor? {
        let anchorItem = collectionView.indexPathsForVisibleItems
            .compactMap { indexPath -> (indexPath: IndexPath, attributes: UICollectionViewLayoutAttributes)? in
                guard let attributes = collectionView.layoutAttributesForItem(at: indexPath) else {
                    return nil
                }
                return (indexPath, attributes)
            }
            .min { lhs, rhs in
                if lhs.attributes.frame.minY == rhs.attributes.frame.minY {
                    return lhs.attributes.frame.minX < rhs.attributes.frame.minX
                }
                return lhs.attributes.frame.minY < rhs.attributes.frame.minY
            }
        guard let anchorItem,
              let model = mediaModel(at: anchorItem.indexPath) else {
            return nil
        }
        let visibleTop = collectionView.contentOffset.y + collectionView.adjustedContentInset.top
        return .init(
            messageID: model.messageID,
            offsetFromVisibleTop: anchorItem.attributes.frame.minY - visibleTop
        )
    }

    /// After a data refresh, find the anchor message again and restore its relative position to offset the jump caused by content added above.
    func restoreViewport(using anchor: ViewportAnchor?) {
        guard let anchor,
              let indexPath = mediaIndexPath(messageID: anchor.messageID) else {
            return
        }
        collectionView.layoutIfNeeded()
        guard let attributes = collectionView.layoutAttributesForItem(at: indexPath) else { return }

        // New contentOffset = the cell's absolute position after refresh - its on-screen relative position before refresh.
        let targetOffsetY = attributes.frame.minY
            - anchor.offsetFromVisibleTop
            - collectionView.adjustedContentInset.top

        // When the anchor cell is near the start or end of the list, the result may exceed the actual scroll range and must be clamped to the valid bounds.
        let minimumOffsetY = -collectionView.adjustedContentInset.top
        let maximumOffsetY = max(
            minimumOffsetY,
            collectionView.contentSize.height
                - collectionView.bounds.height
                + collectionView.adjustedContentInset.bottom
        )
        collectionView.setContentOffset(
            .init(
                x: collectionView.contentOffset.x,
                y: min(max(targetOffsetY, minimumOffsetY), maximumOffsetY)
            ),
            animated: false
        )
    }

    func mediaIndexPath(messageID: String) -> IndexPath? {
        for (sectionIndex, section) in sections.enumerated() {
            if let itemIndex = section.items.firstIndex(where: { $0.messageID == messageID }) {
                return .init(item: itemIndex, section: sectionIndex)
            }
        }
        return nil
    }

    func scrollToInitialPosition() {
        if let initialMessageID,
           let indexPath = mediaIndexPath(messageID: initialMessageID) {
            view.layoutIfNeeded()
            collectionView.scrollToItem(
                at: indexPath,
                at: .centeredVertically,
                animated: false
            )
            return
        }
        scrollToLatestMedia()
    }

    func scrollToLatestMedia() {
        guard let sectionIndex = sections.indices.last,
              let itemIndex = sections[sectionIndex].items.indices.last else {
            return
        }
        view.layoutIfNeeded()
        collectionView.scrollToItem(
            at: .init(item: itemIndex, section: sectionIndex),
            at: .bottom,
            animated: false
        )
    }
}
