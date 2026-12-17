//
//  MomentsPostImageLayoutModel.swift
//  MOSS
//

import MossClientDB

class MomentsPostImageLayoutModel {
    // Layout-related constants
    private var singleImageMaxSize: CGFloat {
        return MomentsPostBaseUI.Content.singleImageMaxSize
    }

    var multiImageSize: CGFloat {
        return MomentsPostBaseUI.Content.multiImageSize
    }

    var imageSpacing: CGFloat {
        return MomentsPostBaseUI.Content.imageSpacing
    }

    var imgWidth: CGFloat = 0
    var imgHeight: CGFloat = 0
    var imageCount: Int = 0

    var height: CGFloat {
        if imageCount == 0 {
            return 0
        } else if imageCount == 1 {
            return imgHeight
        } else {
            // Calculate the height of the multi-image layout
            let isGrid4 = imageCount == 4  // Special case for 4 images: 2x2 layout
            let maxPerRow = isGrid4 ? 2 : 3  // 2 per row for 4 images, 3 per row otherwise
            let rows = isGrid4 ? 2 : (imageCount + maxPerRow - 1) / maxPerRow

            return CGFloat(rows) * multiImageSize + CGFloat(rows - 1) * imageSpacing
        }
    }

    func calculateImageSize(for list: [MomentsPostMediaItem.ImageInfo]) {
        imageCount = list.count

        if imageCount == 1 {
            // Single image mode
            let imageInfo = list[0]
            let width = CGFloat(imageInfo.width)
            let height = CGFloat(imageInfo.height)
            let size = calculateSingleImageSize(width: width, height: height)
            imgWidth = size.width
            imgHeight = size.height
        } else if imageCount > 1 {
            // Multi-image mode; each image has a fixed size
            imgWidth = multiImageSize
            imgHeight = multiImageSize
        } else {
            // No images
            imgWidth = 0
            imgHeight = 0
        }
    }

    /// Calculates the image size in single-image mode
    /// - Parameters:
    ///   - width: Original width
    ///   - height: Original height
    /// - Returns: The calculated width and height
    private func calculateSingleImageSize(width: CGFloat, height: CGFloat) -> (width: CGFloat, height: CGFloat) {
        // Aspect ratio; defaults to 1:1 if width or height is 0
        var aspectRatio: CGFloat
        if width == 0 || height == 0 {
            aspectRatio = 1
        } else {
            aspectRatio = width / height
        }

        var resultWidth: CGFloat = 0
        var resultHeight: CGFloat = 0

        // Ratios of 16:9 and 9:16
        let wideRatio: CGFloat = 16.0 / 9.0
        let tallRatio: CGFloat = 9.0 / 16.0

        if aspectRatio <= wideRatio && aspectRatio >= tallRatio {
            // Images with an aspect ratio between 9:16 and 16:9
            if aspectRatio >= 1 {
                // Wide image; width fixed to singleImageMaxSize
                resultWidth = singleImageMaxSize
                resultHeight = ceil(resultWidth / aspectRatio)
            } else {
                // Tall image; height fixed to singleImageMaxSize
                resultHeight = singleImageMaxSize
                resultWidth = ceil(resultHeight * aspectRatio)
            }
        } else if aspectRatio > wideRatio {
            // Images with an aspect ratio greater than 16:9 use a fixed size
            resultWidth = MomentsPostBaseUI.Content.extremeWideImageMaxSize
            resultHeight = MomentsPostBaseUI.Content.extremeWideImageMinSize
        } else {
            // Images with an aspect ratio less than 9:16 use a fixed size
            resultWidth = MomentsPostBaseUI.Content.extremeWideImageMinSize
            resultHeight = MomentsPostBaseUI.Content.extremeWideImageMaxSize
        }

        return (resultWidth, resultHeight)
    }
}
