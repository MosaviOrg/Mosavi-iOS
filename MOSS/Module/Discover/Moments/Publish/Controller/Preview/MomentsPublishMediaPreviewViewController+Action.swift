//
//  MomentsPublishMediaPreviewViewController+Action.swift
//  MOSS
//

import MossClientUI

extension MomentsPublishMediaPreviewViewController {
    @objc func backAction() {
        navigationController?.popViewController(animated: true)
    }

    @objc func deleteAction() {
        let config = MSSheetConfiguration(
            fromViewController: self,
            titleText: "universal_confirm_delete_action_sheet_title".localized,
            redButtonText: "universal_delete".localized,
            redButtonAction: { [weak self] in
                guard let self else { return }
                self.deleteMedia()
            }
        )
        MSSheet.showSheet(config: config)
    }

    private func deleteMedia() {
        let index = pageIndex
        guard index < mediaData.count else { return }
        deleteBlock?(index)
        mediaData.remove(at: index)
        if mediaData.isEmpty {
            navigationController?.popViewController(animated: true)
            return
        }
        if index >= mediaData.count {
            pageIndex = mediaData.count - 1
        } else {
            pageIndex = index
        }
        reloadData()
        titleLabel.text = "\(pageIndex + 1)/\(mediaData.count)"
    }
}
