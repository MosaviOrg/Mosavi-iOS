//
//  ChannelEditInfoViewController+State.swift
//  MOSS
//

import MossClientNet
import UIKit

extension ChannelEditInfoViewController {
    func refreshCreateButtonState() {
        let name = formView.channelName.trimmingCharacters(in: .whitespacesAndNewlines)
        createButton.isEnabled = !name.isEmpty
    }

    func refreshFormState() {
        formView.refreshState()
        refreshCreateButtonState()
    }

    func updateDraftFromInputs() {
        viewModel?.updateDraft(
            name: channelNameValue(),
            introduction: channelIntroductionValue()
        )
    }

    func setAvatarPreview(image: UIImage?) {
        avatarImageView.setLocalImage(image, scene: .channel)
    }

    func applyDraftIfNeeded() {
        formView.updateContent(
            name: viewModel?.inputChannelName,
            introduction: viewModel?.inputChannelIntroduction
        )
        if let previewImage = viewModel?.avatarPreviewImage {
            setAvatarPreview(image: previewImage)
        } else if let avatarURL = viewModel?.avatarImageURL {
            avatarImageView.setImage(with: avatarURL, scene: .channel)
        } else {
            setAvatarPreview(image: nil)
        }
    }

    func setupPageMode() {
        switch configuration.enterFrom {
        case .create:
            break
        case .detailEditor:
            createButton.setTitle("universal_done_button".localized, for: .normal)
            titleLabel.text = "channel_profile_info_edit_page_title".localized
        case .detailViewer:
            titleLabel.text = "channel_profile_info_entry_label".localized
            formView.setEditingEnabled(false)
            cameraBadgeImageView.isHidden = true
            createButton.isHidden = true
        }
    }
}
