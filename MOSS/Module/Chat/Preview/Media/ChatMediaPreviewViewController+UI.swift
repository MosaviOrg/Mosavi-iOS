//
//  ChatMediaPreviewViewController+UI.swift
//  MOSS
//

import MossKit
import SnapKit

extension ChatMediaPreviewViewController {

    func setupSubviews() {
        browserView.addSubview(allButton)
        browserView.addSubview(downloadButton)
        browserView.addSubview(originalButton)
        allButton.isHidden = !config.showsAllButton
        reloadButton(index: pageIndex)
    }

    func reloadButton(index: Int? = nil) {
        let currIndex = index ?? pageIndex
        guard let model = mediaData.value(of: currIndex) else {
            return
        }
        guard let imageModel = model as? MessageImageModel else {
            showOriginal = false
            return
        }
        showOriginal = !imageModel.localFileExists && !imageModel.imageCacheExists
    }

    func updateButtonStatus(isHidden: Bool) {
        allButton.isHidden = isHidden || !config.showsAllButton
        downloadButton.isHidden = isHidden
        originalButton.isHidden = showOriginal ? isHidden : true
    }

    func updateUI() {
        let bottomPadding = SAFE_AREA_INSETS.bottom + 12.0
        let buttonLength = 28.0
        if showOriginal {
            originalButton.isHidden = false
            originalButton.snp.remakeConstraints { make in
                make.bottom.equalToSuperview().inset(bottomPadding)
                make.right.equalToSuperview().inset(16.0)
            }
            downloadButton.snp.remakeConstraints { make in
                make.width.height.equalTo(buttonLength)
                make.right.equalTo(originalButton.snp.left).offset(-4.0)
                make.centerY.equalTo(originalButton)
            }
            allButton.snp.remakeConstraints { make in
                make.width.height.equalTo(buttonLength)
                make.right.equalTo(downloadButton.snp.left).offset(-4.0)
                make.centerY.equalTo(downloadButton)
            }
        } else {
            originalButton.isHidden = true
            downloadButton.snp.remakeConstraints { make in
                make.width.height.equalTo(buttonLength)
                make.bottom.equalToSuperview().inset(bottomPadding)
                make.right.equalToSuperview().inset(16.0)
            }
            allButton.snp.remakeConstraints { make in
                make.width.height.equalTo(buttonLength)
                make.right.equalTo(downloadButton.snp.left).offset(-4.0)
                make.centerY.equalTo(downloadButton)
            }
        }
    }
}
