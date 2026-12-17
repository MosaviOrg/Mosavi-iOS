//
//  ShareExtImageView.swift
//  MOSS
//

import AVFoundation
import MossKitExtension
import UIKit
import SnapKit

class ShareExtImageView: UIView {

    static func viewHeight(width: CGFloat, count: Int) -> Int {
        if count == 1 {
            return 320
        }

        let rows: CGFloat = ceil(CGFloat(count) / 3)

        let lrPadding: Int = 18
        let offset: Int = 4
        let availableWidth = Int(width) - lrPadding * 2 - offset * 2 // left/right padding and spacing
        let itemSize = Int(availableWidth / 3)

        let height = (itemSize + offset) * Int(rows) - offset // subtract the spacing of the last row

        return height
    }

    struct ThumbnailData {
        var thumbnail: UIImage
        var duration: Int?
    }

    var media: [SharedMedia] = []

    var thumbnails: [ThumbnailData] = []

    let dispatchGroup = DispatchGroup()

    init(media: [SharedMedia]) {
        super.init(frame: .zero)
        self.media = media
        generateThumbnails()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Private

    private func generateThumbnails() {
        for item in media {
            dispatchGroup.enter()
            switch item.type {
            case .image:
                UIImage.thumbnailAsync(from: item.url, maxPixel: 100.0) { thumbImage in
                    if let thumbImage {
                        self.thumbnails.append(ThumbnailData(thumbnail: thumbImage, duration: nil))
                    }
                    self.dispatchGroup.leave()
                }
            case .video:
                let asset = AVAsset(url: item.url)
                asset.generateThumbnail { thumbnail in
                    if let thumbnail {
                        let duration = asset.durationInSeconds
                        self.thumbnails.append(ThumbnailData(thumbnail: thumbnail, duration: duration))
                    }
                    self.dispatchGroup.leave()
                }
            }
        }

        // rerender view when video thumbnail is ready
        dispatchGroup.notify(queue: .main) { [weak self] in
            guard let self else { return }
            setupView()
        }
    }

    private func setupView() {
        if thumbnails.count == 1 {
            setupSingleImageView()
        } else {
            setupGridImageViews()
        }
    }

    private func setupSingleImageView() {
        guard let image = thumbnails.first?.thumbnail else { return }

        let imageView = UIImageView(image: image)
        imageView.contentMode = .scaleAspectFit
        imageView.frame = self.bounds
        imageView.clipsToBounds = true

        if let duration = thumbnails.first?.duration, let imageSize = imageView.image?.size {
            let imageViewSize = imageView.bounds.size
            let contentRect = AVMakeRect(aspectRatio: imageSize, insideRect: CGRect(origin: .zero, size: imageViewSize))
            addDurationLabel(to: imageView, at: (contentRect.maxX, contentRect.maxY), duration: duration)
        }

        self.addSubview(imageView)
    }

    private func setupGridImageViews() {
        let columns: CGFloat = 3
        let spacing: CGFloat = 4
        let totalSpacing = spacing * (columns - 1)
        let availableWidth = self.bounds.width - totalSpacing
        let itemSize = availableWidth / columns

        for (index, item) in thumbnails.prefix(9).enumerated() {
            let rowIndex = CGFloat(index / Int(columns))
            let columnIndex = CGFloat(index % Int(columns))
            let imageView = UIImageView(image: item.thumbnail)
            imageView.contentMode = .scaleAspectFill
            imageView.clipsToBounds = true

            imageView.frame = CGRect(
                x: columnIndex * (itemSize + spacing),
                y: rowIndex * (itemSize + spacing),
                width: itemSize,
                height: itemSize
            ).integral

            if let duration = item.duration {
                addDurationLabel(to: imageView, at: (x: itemSize, y: itemSize), duration: duration)
            }

            self.addSubview(imageView)
        }
    }

    private func addDurationLabel(to imageView: UIImageView, at rect: (x: CGFloat, y: CGFloat), duration: Int) {
        let durationLabel = UILabel()
        durationLabel.text = TimeInterval(duration).formattedDurationString
        durationLabel.textColor = .bgColorContainer
        durationLabel.font = .pingFangRegular(ofSize: .bodySmall)
        durationLabel.textAlignment = .right
        durationLabel.layer.masksToBounds = true

        durationLabel.sizeToFit()
        let labelWidth = durationLabel.bounds.width
        let labelHeight = durationLabel.bounds.height

        imageView.addSubview(durationLabel)

        durationLabel.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(rect.x - labelWidth - 8)
            make.top.equalToSuperview().offset(rect.y - labelHeight - 8)
        }
    }
}
