//
//  GroupCallWaitingControlView.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

class GroupCallWaitingControlView: BaseView {

    // MARK: - Action

    var cancelButtonCallback: (() -> Void)?
    @objc func cancelButtonAction() {
        cancelButtonCallback?()
    }

    var acceptButtonCallback: (() -> Void)?
    @objc func acceptButtonAction() {
        startAcceptingAnimation()
        acceptButtonCallback?()
    }

    // MARK: - UI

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

        acceptButton.layer.add(rotation, forKey: "rotationAnimation")
    }

    override func setupSubviews() {
        addSubview(cancelButton)
        addSubview(acceptButton)
    }

    override func buildConstraints() {
        let wh = ChatCallBaseUI.Control.iconWH
        let centerOffset = 50
        cancelButton.snp.makeConstraints { make in
            make.width.height.equalTo(wh)
            make.top.equalToSuperview()
            make.right.equalTo(self.snp.centerX).offset(-centerOffset)
        }
        acceptButton.snp.makeConstraints { make in
            make.width.height.equalTo(wh)
            make.top.equalToSuperview()
            make.left.equalTo(self.snp.centerX).offset(centerOffset)
        }
    }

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
