//
//  MomentsPublishListView+Drag.swift
//  MOSS
//

extension MomentsPublishListView: UICollectionViewDragDelegate, UICollectionViewDropDelegate {

    func enableDragDropReorder() {
        collectionView.dragInteractionEnabled = true
        collectionView.reorderingCadence = .immediate
        collectionView.dragDelegate = self
        collectionView.dropDelegate = self
    }

    func updateAddButton(hide: Bool) {
        guard viewModel.showAddCell else {
            return
        }
        collectionView.updateAddButton(hide: hide)
    }

    // MARK: - UICollectionViewDragDelegate
    func collectionView(_ collectionView: UICollectionView, itemsForBeginning session: UIDragSession, at indexPath: IndexPath) -> [UIDragItem] {
        // Only allow dragging items in the media section and only the .image or .video cells
        guard indexPath.section == mediaSectionIndex else { return [] }
        let types = sectionTypes[indexPath.section]
        let cellType = types[indexPath.item]
        guard cellType == .image || cellType == .video else { return [] }

        self.endEditing(true)

        let provider = NSItemProvider()
        let item = UIDragItem(itemProvider: provider)
        item.localObject = indexPath
        return [item]
    }

    func collectionView(_ collectionView: UICollectionView, dragSessionWillBegin session: UIDragSession) {
        showTrashZone()
        updateAddButton(hide: false)
    }

    func collectionView(_ collectionView: UICollectionView, dragSessionDidEnd session: UIDragSession) {
        hideTrashZone()
        updateAddButton(hide: true)
    }

    func collectionView(_ collectionView: UICollectionView, dragSessionIsRestrictedToDraggingApplication session: any UIDragSession) -> Bool {
        return true // Restrict dragging to this app only
    }

    // MARK: - UICollectionViewDropDelegate
    func collectionView(_ collectionView: UICollectionView, dropSessionDidUpdate session: UIDropSession, withDestinationIndexPath destinationIndexPath: IndexPath?) -> UICollectionViewDropProposal {
        // Only allow move within the media section and for local drags
        guard session.localDragSession != nil,
              var dest = destinationIndexPath,
              let mediaSection = mediaSectionIndex,
              dest.section == mediaSection else {
            return UICollectionViewDropProposal(operation: .forbidden)
        }
        // If it's video mode, only one item exists; keep destination at 0
        if viewModel.videoAsset != nil {
            dest = IndexPath(item: 0, section: mediaSection)
        } else {
            dest = clampedDestinationIndexPath(for: dest)
        }
        return UICollectionViewDropProposal(operation: .move, intent: .insertAtDestinationIndexPath)
    }

    func collectionView(_ collectionView: UICollectionView, performDropWith coordinator: UICollectionViewDropCoordinator) {
        guard coordinator.proposal.operation == .move,
              let item = coordinator.items.first,
              let sourceIndexPath = item.sourceIndexPath,
              var destinationIndexPath = coordinator.destinationIndexPath,
              let mediaSection = mediaSectionIndex,
              sourceIndexPath.section == mediaSection,
              destinationIndexPath.section == mediaSection else { return }

        // Clamp destination
        if viewModel.videoAsset != nil {
            destinationIndexPath = IndexPath(item: 0, section: mediaSection)
        } else {
            destinationIndexPath = clampedDestinationIndexPath(for: destinationIndexPath)
        }

        // Update data source first
        viewModel.moveAssets(from: sourceIndexPath.item, to: destinationIndexPath.item)

        collectionView.moveItem(at: sourceIndexPath, to: destinationIndexPath)
        coordinator.drop(item.dragItem, toItemAt: destinationIndexPath)
    }

    func collectionView(_ collectionView: UICollectionView, canMoveItemAt indexPath: IndexPath) -> Bool {
        // Only allow moving items in the media section and only .image or .video cells
        guard let mediaSection = mediaSectionIndex, indexPath.section == mediaSection else { return false }
        let type = sectionTypes[indexPath.section][indexPath.item]
        return type == .image || type == .video
    }

    /// Clamp a proposed destination to the last image index (before the `.add` item if present), or to 0 if video mode
    private func clampedDestinationIndexPath(for indexPath: IndexPath) -> IndexPath {
        guard let mediaSection = mediaSectionIndex, indexPath.section == mediaSectionIndex else { return indexPath }
        if viewModel.videoAsset != nil {
            return IndexPath(item: 0, section: mediaSection)
        }
        let lastImageIndex = max(0, viewModel.imageAssets.count - 1)
        let item = min(indexPath.item, lastImageIndex)
        return IndexPath(item: item, section: indexPath.section)
    }
}
