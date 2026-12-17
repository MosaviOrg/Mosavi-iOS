//
//  MomentsPublishViewModel.swift
//  MOSS
//

import MossClientDB
import HXPhotoPicker
import MossKit

protocol MomentsPublishViewModelDelegate: AnyObject {
    func viewModelDidUpdate(_ viewModel: MomentsPublishViewModel)
}

class MomentsPublishViewModel {

    weak var delegate: MomentsPublishViewModelDelegate?

    var imageAssets: [Media] {
        mediaList.filter { $0.asset.mediaType == .photo }
    }

    var videoAsset: Media? {
        mediaList.first { $0.asset.mediaType == .video }
    }

    /// Whether adding videos is allowed
    var allowAddVideo: Bool {
        return imageAssets.isEmpty && videoAsset == nil
    }

    /// Whether to show the add button
    var showAddCell: Bool {
        if videoAsset != nil {
            return false
        }
        return imageAssets.count < PublishMaximumSelectedPhotoCount
    }

    /// Publishing allowed: the current draft is not empty
    var enablePublish: Bool {
        return !isDraftEmpty
    }

    private(set) var inputText: String = ""

    var mediaList: [Media] = []

    func updateInputText(_ text: String) {
        inputText = text
        delegate?.viewModelDidUpdate(self)
    }

    // MARK: - Draft

    var isDraftEmpty: Bool {
        let text = inputText.trimmed
        return text.isEmpty && mediaList.isEmpty
    }

    func loadDraft(_ draft: MomentsDraftModel) async {
        if let draftContent = draft.content {
            inputText = draftContent
        }
        mediaList.removeAll()
        // Load images
        for media in draft.mediaList {
            guard let relativePath = media.localPath else {
                continue
            }
            let absolutePath = FileManager.getAbsolutePath(relativePath)
            // local file must exist
            guard FileManager.default.fileExists(atPath: absolutePath) else {
                continue
            }
            let mediaType: PhotoAsset.MediaType
            switch media.type {
            case .photo:
                mediaType = .photo
            case .video:
                mediaType = .video
            }
            let asset = MomentsPublishService.getPhotoAsset(
                localIdentifier: media.localIdentifier,
                localPath: media.localPath,
                mediaType: mediaType
            )
            if let asset {
                await appendAsset(asset)
            }
        }
    }

    func checkInputText() -> Bool {
        // Remove trailing empty character
        let trimmedTrailingText = inputText.trimmingTrailing
        let data = trimmedTrailingText.data(using: .utf8)
        let byteCount = data?.count ?? 0
        let maxBytesOfText = AppSettings.Moments.maxBytesOfPostText
        if byteCount > maxBytesOfText {
            return false
        }
        return true
    }

    func transformDraft() -> MomentsDraftModel {
        let mediaList = self.mediaList.compactMap { asset in
            let fullPath = asset.asset.url.path
            let relativePath = FileManager.getRelativePath(fullPath)
            let type: MomentsDraftModel.MediaType
            switch asset.asset.mediaType {
            case .photo:
                type = .photo
            case .video:
                type = .video
            }
            let media = MomentsDraftModel.Media(
                type: type,
                localIdentifier: asset.localIdentifier,
                localPath: relativePath,
                size: asset.size
            )
            return media
        }
        return MomentsDraftModel(
            content: inputText.trimmingTrailing,
            mediaList: mediaList
        )
    }
}
