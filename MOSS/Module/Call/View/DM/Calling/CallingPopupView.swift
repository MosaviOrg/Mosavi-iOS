//
//  CallingPopupView.swift
//  MOSS
//

import MossClientUI
import MossClientNet
import Foundation
import SnapKit
import SDWebImage
import MossKit

protocol CallingPopupViewDelegate: AnyObject {
    @MainActor func callingPopupDidTapped()
}

class CallingPopupView: BaseView {
    
    /// save pop up center position
    static var callingPopupCenter: CGPoint?

    weak var delegate: CallingPopupViewDelegate?

    let metadata: ChatCallMetadataProtocol?
    init(metadata: ChatCallMetadataProtocol?) {
        self.metadata = metadata
        let size: CGSize = .init(width: ChatCallBaseUI.Calling.popupWidth,
                                 height: ChatCallBaseUI.Calling.popupHeight)
        super.init(frame: .init(origin: .zero, size: size))
        layer.cornerRadius = 8.0
        layer.masksToBounds = true
        setupGesture()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    var bottomSafePadding = SAFE_AREA_INSETS.bottom + 60.0
    public func updateKeyboardHeight(height: CGFloat) {
        if height == 0 {
            bottomSafePadding = 60.0 + SAFE_AREA_INSETS.bottom
        } else {
            bottomSafePadding = 60.0 + height
        }
        adjustPositionAfterPan()
    }

    // MARK: - Gesture

    private var initialCenter: CGPoint = .zero

    private func setupGesture() {
        let tap = UITapGestureRecognizer.gestureRecognizer { [weak self] _ in
            self?.delegate?.callingPopupDidTapped()
        }
        addGestureRecognizer(tap)

        let panGesture = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
        addGestureRecognizer(panGesture)
    }

    @objc private func handlePan(_ gesture: UIPanGestureRecognizer) {
        guard let superview = self.superview else { return }

        let translation = gesture.translation(in: superview)

        switch gesture.state {
        case .began:
            initialCenter = self.center
        case .changed:
            self.center = CGPoint(x: initialCenter.x + translation.x, y: initialCenter.y + translation.y)
        case .ended, .cancelled:
            adjustPositionAfterPan()
        default:
            break
        }
    }

    private func adjustPositionAfterPan() {
        guard let superview = self.superview else { return }

        let targetX: CGFloat

        if self.center.x < superview.bounds.width / 2 {
            targetX = self.frame.width / 2 + 16
        } else {
            targetX = superview.bounds.width - self.frame.width / 2 - 16
        }

        let targetY: CGFloat
        let topSafePadding = SAFE_AREA_INSETS.top
        targetY = max(self.frame.height / 2 + topSafePadding, min(self.center.y, superview.bounds.height - self.frame.height / 2 - bottomSafePadding))

        UIView.animate(withDuration: 0.25) {
            self.center = CGPoint(x: targetX, y: targetY)
            Self.callingPopupCenter = self.center
        }
    }

    // MARK: - Stream Video

    private var videoView = CallVideoRendererView()
    private func setupVideoView() {
        addSubview(videoView)
        videoView.isHidden = true
        videoView.snp.remakeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    /// Updates the remote Stream video in the call floating window.
    func updateRemoteVideo(source: StreamCallVideoSource?) {
        videoView.update(source: source)
    }

    // MARK: - subview

    override func setupSubviews() {
        setupBackImageView()
        setupBlurEffectView()
        addSubview(avatarImageView)
        setupVideoView()
    }

    override func buildConstraints() {
        avatarImageView.snp.makeConstraints { make in
            make.width.height.equalTo(ChatCallBaseUI.Calling.popupAvatarWH)
            make.center.equalToSuperview()
        }
    }

    private let backImageView = UIImageView()
    private func setupBackImageView() {
        let backImageURL = metadata?.callAvatartURL
        backImageView.sd_setImage(with: backImageURL, placeholderImage: .defaultAvatar)
        backImageView.contentMode = .scaleAspectFill

        addSubview(backImageView)
        backImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    private let blurEffectView = UIVisualEffectView(effect: UIBlurEffect(style: .light))
    private func setupBlurEffectView() {
        addSubview(blurEffectView)
        blurEffectView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    lazy var avatarImageView: UIImageView = {
        let backImageURL = metadata?.callAvatartURL
        let imageView = UIImageView()
        imageView.layer.cornerRadius = 4.0
        imageView.layer.masksToBounds = true
        imageView.sd_setImage(with: backImageURL, placeholderImage: .defaultAvatar)
        return imageView
    }()

}
