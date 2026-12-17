//
//  CallWaitingPopupView.swift
//  MOSS
//

import MossClientUI
import MossClientNet
import Foundation
import SnapKit
import SDWebImage
import MossKit

protocol CallWaitingPopupViewDelegate: AnyObject {
    @MainActor func waitingPopupDidTapped()
    func popupCancelCall()
    func popupAcceptCall()
}

class CallWaitingPopupView: BaseView {

    weak var delegate: CallWaitingPopupViewDelegate?

    let selfIsCaller: Bool
    let isVideoCall: Bool?
    /// User display data for the call UI.
    let metadata: ChatCallMetadataProtocol?
    init(selfIsCaller: Bool, isVideoCall: Bool?, metadata: ChatCallMetadataProtocol?) {
        self.selfIsCaller = selfIsCaller
        self.isVideoCall = isVideoCall
        self.metadata = metadata
        super.init(frame: .zero)
        setupUI()
        setupBlurEffectView()
        setupTap()
        updateUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func updateUI() {
        avatarImageView.sd_setImage(with: metadata?.callAvatartURL, placeholderImage: .defaultAvatar)
        nameLabel.text = metadata?.callName
        if selfIsCaller {
            descLabel.text = "video_call_float_wait_for_response".localized
        } else {
            if isVideoCall == true {
                descLabel.text = "video_call_float_call_request_video".localized
            } else {
                descLabel.text = "video_call_float_call_request_voice".localized
            }
        }
    }

    let rotationKey = "rotationAnimation"
    func startAcceptingAnimation() {
        if acceptButton.layer.animation(forKey: rotationKey) != nil {
            return
        }
        acceptButton.image = .callAccepting72
        let rotation = CABasicAnimation(keyPath: "transform.rotation")
        rotation.fromValue = CGFloat(Double.pi * 2)
        rotation.toValue = 0
        rotation.duration = 1.0
        rotation.repeatCount = .infinity

        acceptButton.layer.add(rotation, forKey: rotationKey)
    }

    /// Restores the normal answer button when the answer flow has not started or has failed.
    func stopAcceptingAnimation() {
        acceptButton.layer.removeAnimation(forKey: rotationKey)
        acceptButton.image = .callAccept72
    }

    // MARK: - Action

    private func setupTap() {
        let tap = UITapGestureRecognizer.gestureRecognizer { [weak self] _ in
            self?.delegate?.waitingPopupDidTapped()
        }
        addGestureRecognizer(tap)
    }

    @objc func cancelButtonAction() {
        self.delegate?.popupCancelCall()
    }

    @objc func acceptButtonAction() {
        startAcceptingAnimation()
        self.delegate?.popupAcceptCall()
    }

    // MARK: - UI

    private func setupUI() {
        backgroundColor = .black26
        layer.cornerRadius = 10.0
        layer.masksToBounds = true
    }

    private let blurEffectView = UIVisualEffectView(effect: UIBlurEffect(style: .dark))
    private func setupBlurEffectView() {
        insertSubview(blurEffectView, belowSubview: avatarImageView)
        blurEffectView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    override func setupSubviews() {
        addSubview(avatarImageView)
        addSubview(labelView)
        labelView.addSubview(nameLabel)
        labelView.addSubview(descLabel)
        addSubview(cancelButton)
        if !selfIsCaller {
            addSubview(acceptButton)
        }
    }

    override func buildConstraints() {
        let offset = ChatCallBaseUI.Popup.lrOffset
        avatarImageView.snp.makeConstraints { make in
            make.width.height.equalTo(ChatCallBaseUI.Popup.avatarWH)
            make.left.equalTo(offset)
            make.centerY.equalToSuperview()
        }
        labelView.snp.makeConstraints { make in
            make.top.equalTo(nameLabel)
            make.bottom.equalTo(descLabel)
            make.centerY.equalTo(avatarImageView)
            make.left.equalTo(avatarImageView.snp.right).offset(offset)
            make.right.equalTo(cancelButton.snp.left)
        }
        nameLabel.snp.makeConstraints { make in
            make.left.top.right.equalTo(labelView)
        }
        descLabel.snp.makeConstraints { make in
            make.left.bottom.right.equalTo(labelView)
        }
        if selfIsCaller {
            cancelButton.snp.makeConstraints { make in
                make.width.height.equalTo(ChatCallBaseUI.Popup.iconWH)
                make.centerY.equalToSuperview()
                make.right.equalToSuperview().offset(-offset)
            }
        } else {
            acceptButton.snp.makeConstraints { make in
                make.width.height.equalTo(ChatCallBaseUI.Popup.iconWH)
                make.centerY.equalToSuperview()
                make.right.equalToSuperview().offset(-offset)
            }
            cancelButton.snp.makeConstraints { make in
                make.width.height.equalTo(ChatCallBaseUI.Popup.iconWH)
                make.centerY.equalToSuperview()
                make.right.equalTo(acceptButton.snp.left).offset(-ChatCallBaseUI.Popup.iconOffset)
            }
        }
    }

    lazy var avatarImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.layer.cornerRadius = 4.0
        imageView.layer.masksToBounds = true
        return imageView
    }()

    lazy var labelView: UIView = {
        return UIView()
    }()

    lazy var nameLabel: UILabel = {
        let label = UILabel()
        label.textColor = .white80
        label.font = .pingFangSemibold(ofSize: .titleSmall)
        return label
    }()

    lazy var descLabel: UILabel = {
        let label = UILabel()
        label.textColor = .white80
        label.font = .pingFangRegular(ofSize: .titleSmall)
        return label
    }()

    lazy var cancelButton: CustomButton = {
        let button = CustomButton()
        button.image = .callCancel72
        button.addTarget(self, action: #selector(cancelButtonAction), for: .touchUpInside)
        return button
    }()

    lazy var acceptButton: CustomButton = {
        let button = CustomButton()
        button.image = .callAccept72
        button.addTarget(self, action: #selector(acceptButtonAction), for: .touchUpInside)
        return button
    }()
}
