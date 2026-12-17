//
//  CallingCommonBackView.swift
//  MOSS
//

import MossClientUI
import Foundation
import SnapKit
import SDWebImage

class CallingCommonBackView: BaseView {

    init(backImageURL: URL?) {
        super.init(frame: .zero)
        updateUI(backImageURL: backImageURL)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Update

    var backImageURL: URL?
    func updateUI(backImageURL: URL?) {
        self.backImageURL = backImageURL
        backImageView.sd_setImage(with: backImageURL, placeholderImage: .defaultAvatar)
    }

    // MARK: - Subview

    override func setupSubviews() {
        setupBackImageView()
        setupGradientLayer()
        setupBlurEffectView()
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

    private let gradientContainerView = UIView()
    private let gradientLayer = CAGradientLayer()
    private func setupGradientLayer() {
        gradientLayer.colors = [
            UIColor.black.withAlphaComponent(0.6).cgColor,
            UIColor.black.withAlphaComponent(0.0).cgColor,
            UIColor.black.withAlphaComponent(0.6).cgColor
        ]
        gradientLayer.locations = [0.0, 0.5, 1.0]
        gradientLayer.frame = self.bounds

        gradientContainerView.layer.addSublayer(gradientLayer)

        addSubview(gradientContainerView)
        gradientContainerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    private let blurEffectView = UIVisualEffectView(effect: UIBlurEffect(style: .dark))
    private func setupBlurEffectView() {
        addSubview(blurEffectView)
        blurEffectView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }
}
