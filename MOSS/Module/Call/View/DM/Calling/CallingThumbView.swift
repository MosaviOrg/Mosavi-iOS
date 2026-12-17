//
//  CallingThumbView.swift
//  MOSS
//

import MossClientUI
import Foundation
import SnapKit
import SDWebImage

class CallingThumbView: BaseView {

    var backImageURL: URL?
    init(backImageURL: URL? = nil) {
        super.init(frame: .zero)
        layer.cornerRadius = 4.0
        layer.masksToBounds = true
        setupGesture()
        updateUI(backImageURL: backImageURL)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func updateUI(backImageURL: URL?) {
        self.backImageURL = backImageURL
        backImageView.sd_setImage(with: backImageURL, placeholderImage: .defaultAvatar)
        avatarImageView.sd_setImage(with: backImageURL, placeholderImage: .defaultAvatar)
    }

    // MARK: - Action

    var viewTapAction: (() -> Void)?
    private func setupGesture() {
        let tap = UITapGestureRecognizer.gestureRecognizer { [weak self] _ in
            self?.viewTapAction?()
        }
        addGestureRecognizer(tap)
    }

    // MARK: - subview

    override func setupSubviews() {
        setupBackImageView()
        setupBlurEffectView()
        addSubview(avatarImageView)
    }

    override func buildConstraints() {
        avatarImageView.snp.makeConstraints { make in
            make.width.height.equalTo(ChatCallBaseUI.Calling.popupAvatarWH)
            make.center.equalToSuperview()
        }
    }

    private let backImageView = UIImageView()
    private func setupBackImageView() {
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
        let imageView = UIImageView()
        imageView.layer.cornerRadius = 4.0
        imageView.layer.masksToBounds = true
        return imageView
    }()
}
