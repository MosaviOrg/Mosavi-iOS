//
//  MomentsPublishListView+Trash.swift
//  MOSS
//

extension MomentsPublishListView: UIDropInteractionDelegate {

    func showTrashZone() {
        trashView.show()
    }

    func hideTrashZone() {
        trashView.hide()
    }

    func dropInteraction(_ interaction: UIDropInteraction, canHandle session: UIDropSession) -> Bool {
        // Only accept local drags from our collectionView
        return session.localDragSession != nil
    }

    func dropInteraction(_ interaction: UIDropInteraction, sessionDidEnter session: UIDropSession) {
        // Highlight when hovered
        trashView.state = .on
    }

    func dropInteraction(_ interaction: UIDropInteraction, sessionDidExit session: UIDropSession) {
        // Unhighlight when exited
        trashView.state = .off
    }

    func dropInteraction(_ interaction: UIDropInteraction, sessionDidUpdate session: UIDropSession) -> UIDropProposal {
        // Move indicates we will remove from source
        return UIDropProposal(operation: .move)
    }

    func dropInteraction(_ interaction: UIDropInteraction, performDrop session: UIDropSession) {
        defer { hideTrashZone() }
        guard let mediaSection = mediaSectionIndex else {
            return
        }
        // Get original indexPath from localObject
        guard let idx = session.items.first?.localObject as? IndexPath,
              idx.section == mediaSection else {
            return
        }
        // Remove from ViewModel and collection
        viewModel.removeAsset(at: idx.item)
        collectionView.reloadSections(.init(integer: mediaSection))
        updateAddButton(hide: true)
    }
}
