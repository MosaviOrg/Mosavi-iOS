//
//  MomentsContentImageView.swift
//  MOSS
//

import MossClientUI
import MossClientNet
import MossClientDB
import SnapKit
import UIKit
import MossKit

class MomentsContentImageView: BaseView, MomentsPostContentViewProtocol {

    private var contentModel: MomentsPostContentModel?
    private var layoutModel: MomentsPostImageLayoutModel? {
        return contentModel?.layout.imageLayout
    }

    private(set) var imageList: [MomentsPostMediaItem.ImageInfo] = []
    private(set) var imageViews: [LoadingImageView] = []

    func updateUI(with postModel: MomentsPostModel) {
        self.contentModel = postModel.contentModel
        imageList.removeAll()

        postModel.contentModel.mediaList.forEach { item in
            if case let .image(imageInfo) = item {
                imageList.append(imageInfo)
            }
        }
        updateImageViews()
    }

    func loadImage(_ imageView: LoadingImageView,
                   with imageInfo: MomentsPostMediaItem.ImageInfo) {
        if imageInfo.localFileExists {
            // Local image exists; use it
            imageView.setLocalImage(with: imageInfo.localPathURL)
        } else if let thumbnail = imageInfo.thumbnail {
            // The new pipeline prefers the standalone thumbnail.
            let displayURL = MomentsMediaURLBuilder.displayURL(thumbnail)
            imageView.setImage(with: displayURL)
        } else if let url = imageInfo.url {
            // Use the remote image
            let displayURL = MomentsMediaURLBuilder.displayURL(url)
            imageView.setImage(with: displayURL)
        }
    }

    // MARK: - UI

    private func updateImageViews() {
        clearImageViews()

        if imageList.isEmpty {
            return
        }

        if imageList.count == 1 {
            // Single-image layout
            setupSingleImageView()
        } else {
            // Multi-image layout
            setupMultipleImageViews()
        }
    }

    /// Clears existing views
    private func clearImageViews() {
        imageViews.forEach {
            $0.prepareForReuse()
            $0.removeFromSuperview()
        }
        imageViews.removeAll()
    }

    private func setupSingleImageView() {
        let imageInfo = imageList[0]
        let imageView = createImageView(index: 0)
        imageViews.append(imageView)
        addSubview(imageView)

        // Use the values from the layout model instead of computing
        let finalWidth = layoutModel?.imgWidth ?? 0
        let finalHeight = layoutModel?.imgHeight ?? 0

        // Set constraints
        imageView.snp.makeConstraints { make in
            make.left.top.equalToSuperview()
            make.width.equalTo(finalWidth)
            make.height.equalTo(finalHeight)
        }

        // Load the image
        loadImage(imageView, with: imageInfo)
    }

    private func setupMultipleImageViews() {
        // Determine rows and columns
        let isGrid4 = imageList.count == 4  // Special case for 4 images: 2x2 layout
        let maxPerRow = isGrid4 ? 2 : 3  // 2 per row for 4 images, 3 per row otherwise

        for (index, imageInfo) in imageList.enumerated() {
            let imageView = createImageView(index: index)
            imageViews.append(imageView)
            addSubview(imageView)

            // Calculate the position in the grid
            let row = index / maxPerRow
            let col = index % maxPerRow

            let multiImageSize = layoutModel?.multiImageSize ?? 0
            let imageSpacing = layoutModel?.imageSpacing ?? 5
            let xOffset = CGFloat(col) * (multiImageSize + imageSpacing)
            let yOffset = CGFloat(row) * (multiImageSize + imageSpacing)

            // Set constraints
            imageView.snp.makeConstraints { make in
                make.left.equalToSuperview().offset(xOffset)
                make.top.equalToSuperview().offset(yOffset)
                make.width.height.equalTo(multiImageSize)
            }

            // Load the image
            loadImage(imageView, with: imageInfo)
        }
    }

    private func createImageView(index: Int) -> LoadingImageView {
        let imageView = LoadingImageView(loadingAnimationFilePath: AppTool.resourceLoadingAnimationFilePath)
        imageView.layer.cornerRadius = 0.0
        let tap = UITapGestureRecognizer.gestureRecognizer { [weak self] _ in
            guard let self else { return }
            presentImagePreview(at: index)
        }
        imageView.addGestureRecognizer(tap)
        imageView.isUserInteractionEnabled = true
        return imageView
    }
}
