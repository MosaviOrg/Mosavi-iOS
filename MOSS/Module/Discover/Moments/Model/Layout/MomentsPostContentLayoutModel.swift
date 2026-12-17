//
//  MomentsPostContentLayoutModel.swift
//  MOSS
//

import MossClientDB
import YYText

class MomentsPostContentLayoutModel {
    private(set) var textLayout: MomentsPostTextLayoutModel = MomentsPostTextLayoutModel(
        maxNumberOfLines: AppSettings.Moments.maxNumberOfLines,
        textLineHeight: MomentsPostBaseUI.Content.textLineHeight
    )
    private(set) var imageLayout: MomentsPostImageLayoutModel = MomentsPostImageLayoutModel()
    private(set) var videoLayout: MomentsPostVideoLayoutModel = MomentsPostVideoLayoutModel()

    var height: CGFloat {
        var items = [textLayout.height, imageLayout.height, videoLayout.height]
        items = items.filter { $0 > 0 }  // Filter out items with zero height
        var height: CGFloat = 0
        for item in items {
            if height > 0 {
                height += MomentsPostBaseUI.commonPadding  // Add spacing
            }
            height += item
        }
        return height
    }

    func calculateLayout(attributedText: NSAttributedString,
                         mediaList: [MomentsPostMediaItem]) {
        /* text */
        textLayout.calculateTextViewHeight(attributedText)

        /* media */
        var imageList = [MomentsPostMediaItem.ImageInfo]()
        var videoList = [MomentsPostMediaItem.VideoInfo]()
        for item in mediaList {
            switch item {
            case let .image(imageInfo):
                imageList.append(imageInfo)
            case let .video(videoInfo):
                videoList.append(videoInfo)
            case .unknown:
                break
            }
        }

        imageLayout.calculateImageSize(for: imageList)
        videoLayout.calculateVideoSize(for: videoList)
    }
}
