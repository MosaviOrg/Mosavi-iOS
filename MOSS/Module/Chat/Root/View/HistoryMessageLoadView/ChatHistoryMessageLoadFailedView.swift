//
//  ChatHistoryMessageLoadFailedView.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

class ChatHistoryMessageLoadFailedView: BaseView {
    var retryButtonTapped: (() -> Void)?
    var closeButtonTapped: (() -> Void)?

    @objc func retryButtonAction() {
        retryButtonTapped?()
    }
    func closeButtonAction() {
        closeButtonTapped?()
    }

    override func setupSubviews() {
        backgroundColor = .error6

        tipsContentView.addSubview(retryButton)
        tipsContentView.addSubview(textLabel)
        addSubview(tipsContentView)
        addSubview(closeButton)
    }

    override func buildConstraints() {

        retryButton.snp.makeConstraints { make in
            make.centerY.equalTo(textLabel)
            make.left.equalToSuperview()
            make.size.equalTo(20)
        }
        textLabel.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview().inset(6)
            make.left.equalTo(retryButton.snp.right).offset(4)
            make.right.equalToSuperview()
        }
        tipsContentView.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview()
            make.centerX.equalToSuperview()
            make.left.right.lessThanOrEqualToSuperview().inset(38)
        }
        closeButton.snp.makeConstraints { make in
            make.centerY.equalTo(tipsContentView)
            make.right.equalToSuperview().inset(8)
            make.left.equalTo(tipsContentView.snp.right).offset(10)
            make.size.equalTo(20)
        }
    }

    lazy var tipsContentView: UIView = {
        let view = UIView()

        // Add tap gesture
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(retryButtonAction))
        view.addGestureRecognizer(tapGesture)
        view.isUserInteractionEnabled = true

        return view
    }()

    lazy var retryButton: CustomButton = {
        let button = CustomButton()
        let originalImage: UIImage = .retryWhite
        let tintedImage = originalImage.withRenderingMode(.alwaysTemplate)
        button.image = tintedImage
        button.tintColor = .white

        return button
    }()

    lazy var textLabel: UILabel = {
        let label = UILabel()
        label.text = "chats_syncing_history_failed_retry_banner_tip".localized
        label.textColor = .white100
        label.font = .pingFangRegular(ofSize: .bodyMedium)
        label.textAlignment = .left
        label.numberOfLines = 0
        return label
    }()

    lazy var closeButton: CustomButton = {
        let button = CustomButton()
        let originalImage: UIImage = .closeX20
        let tintedImage = originalImage.withRenderingMode(.alwaysTemplate)
        button.image = tintedImage
        button.tintColor = .white

        button.addActionBlock { [weak self] _ in
            self?.closeButtonAction()
        }
        return button
    }()
}
