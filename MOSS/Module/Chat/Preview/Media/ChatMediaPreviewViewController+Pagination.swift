//
//  ChatMediaPreviewViewController+Pagination.swift
//  MOSS
//

extension ChatMediaPreviewViewController {

    /// When near either end of the loaded media, load older or newer media according to the Loader's paging strategy.
    /// Preview does not distinguish page entry points; the loadable range is determined by the Loader's current snapshot and boundary state.
    func loadMediaIfNeeded(currentIndex: Int) {
        let preloadThreshold = 2
        if currentIndex <= preloadThreshold {
            loadOlderMedia()
        }
        if currentIndex >= mediaData.count - 1 - preloadThreshold {
            loadNewerMedia()
        }
    }

    private func loadOlderMedia() {
        let currentMessageID = mediaData.value(of: pageIndex)?.messageID
        config.mediaHistoryLoader.loadOlderMedia { [weak self] models in
            guard let self else { return }
            guard !models.isEmpty else { return }

            // The Loader inserted older media at the head of the data; relocate the current message to avoid a page jump.
            if let currentMessageID,
               let updatedIndex = mediaData.firstIndex(where: { $0.messageID == currentMessageID }) {
                pageIndex = updatedIndex
            }
            reloadData()
            reloadButton()
        }
    }

    private func loadNewerMedia() {
        config.mediaHistoryLoader.loadNewerMedia { [weak self] models in
            guard let self, !models.isEmpty else { return }
            // Newer media is appended at the tail and does not change the current message index.
            reloadData()
            reloadButton()
        }
    }
}
