//
//  ChannelGuideViewController.swift
//  MOSS
//

import MossClientUI
import UIKit
import MossKit
import SnapKit

final class ChannelGuideViewController: BaseViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .bgColorContainer
        navigationItem.title = "channel_create_channel_guide_title".localized
    }

    override func setupSubviews() {
        view.addSubview(illustrationView)
        view.addSubview(featureLabel)
        view.addSubview(createButton)
    }

    override func buildConstaints() {
        illustrationView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            if let nx_navigationBar {
                make.top.equalTo(nx_navigationBar.snp.bottom).offset(110)
            } else {
                make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(110)
            }
            make.width.equalTo(240)
            make.height.equalTo(232)
        }

        featureLabel.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(16)
            make.right.equalToSuperview().inset(16)
            make.top.equalTo(illustrationView.snp.bottom).offset(60)
        }

        createButton.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(16)
            make.right.equalToSuperview().inset(16)
            make.height.equalTo(40)
            make.bottom.equalTo(view.safeAreaLayoutGuide.snp.bottom).inset(24)
            make.top.greaterThanOrEqualTo(featureLabel.snp.bottom).offset(20)
        }
    }

    @objc
    private func createButtonAction() {
        ChannelService.pushChannelCreatePage()
    }

    private lazy var illustrationView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = .channelGuideIllustration
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()

    private lazy var featureLabel: BulletLabel = {
        let label = BulletLabel()
        label.setAttributedText(
            "channel_create_channel_guide_feature_desc".localized,
            font: .pingFangSemibold(ofSize: .titleSmall),
            textColor: .textColorSecondary,
            lineHeight: 18,
            paragraphSpacing: 4
        )
        return label
    }()

    private lazy var createButton: VariantButton = {
        let button = VariantButton(.primary)
        button.setTitle("channel_create_channel_guide_create_btn".localized, for: .normal)
        button.addTarget(self, action: #selector(createButtonAction), for: .touchUpInside)
        return button
    }()

}

extension ChannelGuideViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorPage
    }
}
