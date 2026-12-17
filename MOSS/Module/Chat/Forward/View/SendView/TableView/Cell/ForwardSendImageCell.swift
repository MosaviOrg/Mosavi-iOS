//
//  ForwardSendImageCell.swift
//  MOSS
//

import MossClientUI
import Foundation
import MossClientNet
import SnapKit
import MossKit
import SDWebImage

class ForwardSendImageCell: BaseTableViewCell, ChatForwardSendCellProtocol {

    static let imageHeight: CGFloat = 120
    static let bottomPadding: CGFloat = 4
    static let cellHeight = imageHeight + bottomPadding
    private var encryptedImagePlaintext: String?

    func bind(sharedData: ForwardSharedData?) {
        guard case let .image(image) = sharedData?.firstItem else {
            return
        }
        sharedImageView.image = nil
        switch image {
        case .local(let url):
            encryptedImagePlaintext = nil
            let image = UIImage.thumbnail(from: url)
            sharedImageView.image = image
        case .remote(let url, _):
            encryptedImagePlaintext = nil
            sharedImageView.sd_setImage(with: url)
        case .encryptedRemote(let image):
            refresh(encryptedImage: image)
        }
    }

    private func refresh(encryptedImage image: ForwardSharedItem.EncryptedImage) {
        encryptedImagePlaintext = image.plaintext
        guard let source = encryptedSource(
            plaintext: image.plaintext,
            thumbnail: image.thumbnail,
            fileKey: image.fileKey
        ) else {
            return
        }

        if let cachedURL = EncryptedMessageImageSDWebImage.cacheURL(source: source, thumbnail: true) {
            sharedImageView.image = UIImage(contentsOfFile: cachedURL.path)
            return
        }

        guard let thumbURL = EncryptedMessageImageSDWebImage.remoteURL(source: source, thumbnail: true),
              let context = EncryptedMessageImageSDWebImage.context(source: source, thumbnail: true) else {
            return
        }
        sharedImageView.sd_setImage(with: thumbURL, placeholderImage: nil, context: context, progress: nil, completed: { [weak self] loadedImage, error, _, url in
            guard self?.encryptedImagePlaintext == image.plaintext, url == thumbURL else {
                return
            }
            if loadedImage == nil || error != nil {
                ChatELog("ForwardSendImageCell download encrypted thumbnail failed: \(String(describing: error))")
            }
        })
    }

    private func encryptedSource(plaintext: String, thumbnail: String?, fileKey: String) -> EncryptedMessageSource? {
        guard let fileKeyData = Data(base64Encoded: fileKey) else {
            return nil
        }
        return EncryptedMessageSource(plaintext: plaintext, thumbPath: thumbnail, fileKey: fileKeyData, kind: .image)
    }

    // MARK: - layout

    override func setupSubviews() {
        addSubview(sharedImageView)
    }

    override func buildConstraints() {
        sharedImageView.snp.makeConstraints {
            $0.top.equalToSuperview()
            $0.centerX.equalToSuperview()
            $0.width.equalToSuperview().offset(-2 * 20)
            $0.height.equalTo(Self.imageHeight)
        }
    }

    lazy var sharedImageView: UIImageView = {
        let view = UIImageView()
        view.contentMode = .scaleAspectFit
        return view
    }()
}
