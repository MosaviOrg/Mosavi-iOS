//
//  ChatMessageImageCell.swift
//  MOSS
//

import MossClientUI
import MossClientCore
import MossKit
import Lottie
import SnapKit
import SDWebImage

class ChatMessageImageCell: ChatMessageBaseCell {

    var imageModel: MessageImageModel? {
        return cellModel as? MessageImageModel
    }

    private var status: LoadingImageView.Status {
        get { msgImageView.status }
        set { msgImageView.status = newValue }
    }

    // MARK: - Override

    override func prepareForReuse() {
        super.prepareForReuse()
        msgImageView.prepareForReuse()
    }

    override func updateUI() {
        super.updateUI()
        guard let imageModel else {
            status = .success
            return
        }
        updateImageContent(with: imageModel)
    }

    override var canHandleTap: Bool {
        if status == .failed || status == .loading {
            return true
        }
        return super.canHandleTap
    }

    override func handleTapAction() {
        if status == .failed {
            updateUI()
        }
        super.handleTapAction()
    }

    // MARK: Image Loading

    func updateImageContent(with imageModel: MessageImageModel) {
        status = .loading
        if imageModel.localFileExists {
            msgImageView.setLocalImage(with: imageModel.localPathURL)
            return
        }
        if loadCachedThumbnail(with: imageModel) {
            return
        }
        loadRemoteThumbnail(with: imageModel)
    }

    func loadCachedThumbnail(with imageModel: MessageImageModel) -> Bool {
        guard imageModel.thumbCacheExists,
              let thumbCachePath = imageModel.thumbCachePath else {
            return false
        }
        // On a cache hit, both regular and encrypted images use the local file, avoiding repeated remote loading.
        let thumbCacheURL = URL(fileURLWithPath: thumbCachePath)
        msgImageView.setLocalImage(with: thumbCacheURL)
        return true
    }

    func loadRemoteThumbnail(with imageModel: MessageImageModel) {
        guard let thumbImageURL = imageModel.thumbImageURL else {
            return
        }
        // Download the remote image when there is no local cache.
        msgImageView.msgImageView.sd_setImage(with: thumbImageURL) { [weak self] image, error, _, url in
            guard thumbImageURL == url else {
                return
            }
            if let error = error as? NSError, error.code == SDWebImageError.cancelled.rawValue {
                // FIX: Cell reuse and imageView cancel last setImage
                return
            }
            if image != nil && error == nil {
                self?.status = .success
            } else {
                self?.status = .failed
                MSLogger.error("ChatMessageImageCell load image failed: \(String(describing: error))", category: .network)
            }
        }
    }

    // MARK: - UI
    override func setupSubviews() {
        super.setupSubviews()
        containerView.addSubview(msgImageView)
    }

    override func buildConstraints() {
        super.buildConstraints()
        msgImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    lazy var msgImageView: LoadingImageView = {
        let imageView = LoadingImageView(frame: .zero, loadingAnimationFilePath: AppTool.resourceLoadingAnimationFilePath)
        return imageView
    }()

    lazy var backView: UIView = {
        let view = UIView()
        view.backgroundColor = .gray4
        view.layer.cornerRadius = 4.0
        return view
    }()
}
