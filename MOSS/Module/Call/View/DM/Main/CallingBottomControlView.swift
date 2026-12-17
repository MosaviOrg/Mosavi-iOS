//
//  CallingBottomControlView.swift
//  MOSS
//

import MossClientUI
import Foundation
import SnapKit
import MossKit
import AVKit
import AVFoundation

class CallingBottomControlView: BaseView {

    let selfIsCaller: Bool
    init(selfIsCaller: Bool, initCameraEnable: Bool) {
        self.selfIsCaller = selfIsCaller
        self.cameraEnable = initCameraEnable
        super.init(frame: .zero)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    var microEnable: Bool = true {
        didSet {
            microButton.image = microEnable ? .callControlMicroEnable : .callControlMicroDisable
        }
    }
    var cameraEnable: Bool = false {
        didSet {
            cameraButton.image = cameraEnable ? .callControlCameraEnable : .callControlCameraDisable
        }
    }
    var audioDevice: CallAudioDevice = .earpiece {
        didSet {
            soundButton.image = audioDevice.displayIcon
            updateAudioRoutePickerAvailability()
        }
    }

    private func updateAudioRoutePickerAvailability() {
        let session = AVAudioSession.sharedInstance()
        let hasExternalOutput = session.currentRoute.outputs.contains {
            $0.portType != .builtInSpeaker && $0.portType != .builtInReceiver
        }
        let hasExternalInput = session.availableInputs?.contains {
            $0.portType != .builtInMic
        } ?? false
        audioRoutePickerView.isHidden = hasExternalOutput == false && hasExternalInput == false
    }

    func beginCall() {
        acceptButton.removeFromSuperview()
        cancelButton.snp.remakeConstraints { make in
            make.width.height.equalTo(ChatCallBaseUI.Control.iconWH)
            make.centerX.equalToSuperview()
            make.top.equalTo(cameraButton.snp.bottom).offset(ChatCallBaseUI.Control.iconOffset)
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

        acceptButton.layer.add(rotation, forKey: "rotationAnimation")
    }

    /// Stops the loading animation and restores the normal answer button when the answer request fails.
    func stopAcceptingAnimation() {
        acceptButton.layer.removeAnimation(forKey: rotationKey)
        acceptButton.image = .callAccept72
    }

    // MARK: - Action

    var microButtonCallback: ((Bool) -> Void)?
    @objc func microButtonAction() {
        microEnable = !microEnable
        microButtonCallback?(microEnable)
    }

    var cameraButtonCallback: ((Bool) -> Void)?
    @objc func cameraButtonAction() {
        cameraEnable = !cameraEnable
        cameraButtonCallback?(cameraEnable)
    }

    var soundButtonCallback: (() -> Void)?
    @objc func soundButtonAction() {
        soundButtonCallback?()
    }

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

    override func setupSubviews() {
        addSubview(microButton)
        addSubview(cameraButton)
        addSubview(soundButton)
        addSubview(audioRoutePickerView)
        addSubview(cancelButton)
        updateAudioRoutePickerAvailability()
        if !self.selfIsCaller {
            addSubview(acceptButton)
        }
    }

    override func buildConstraints() {
        let wh = ChatCallBaseUI.Control.iconWH
        let offset = ChatCallBaseUI.Control.offset
        cameraButton.snp.makeConstraints { make in
            make.width.height.equalTo(wh)
            make.top.centerX.equalToSuperview()
        }
        microButton.snp.makeConstraints { make in
            make.width.height.equalTo(wh)
            make.right.equalTo(cameraButton.snp.left).offset(-offset)
            make.top.equalToSuperview()
        }
        soundButton.snp.makeConstraints { make in
            make.width.height.equalTo(wh)
            make.left.equalTo(cameraButton.snp.right).offset(offset)
        }
        audioRoutePickerView.snp.makeConstraints { make in
            make.edges.equalTo(soundButton)
        }
        let iconOffset = ChatCallBaseUI.Control.iconOffset
        if self.selfIsCaller {
            cancelButton.snp.makeConstraints { make in
                make.width.height.equalTo(wh)
                make.centerX.equalToSuperview()
                make.top.equalTo(cameraButton.snp.bottom).offset(iconOffset)
            }
        } else {
            cancelButton.snp.makeConstraints { make in
                make.width.height.equalTo(wh)
                make.top.equalTo(cameraButton.snp.bottom).offset(iconOffset)
                make.right.equalTo(cameraButton.snp.centerX).offset(-ChatCallBaseUI.Control.centerOffset)
            }
            acceptButton.snp.makeConstraints { make in
                make.width.height.equalTo(wh)
                make.top.equalTo(cancelButton)
                make.left.equalTo(cameraButton.snp.centerX).offset(ChatCallBaseUI.Control.centerOffset)
            }
        }
    }

    lazy var microButton: CustomButton = {
        let button = CustomButton()
        button.image = .callControlMicroEnable
        button.addTarget(self, action: #selector(microButtonAction), for: .touchUpInside)
        return button
    }()

    lazy var cameraButton: CustomButton = {
        let button = CustomButton()
        button.image = cameraEnable ? .callControlCameraEnable : .callControlCameraDisable
        button.addTarget(self, action: #selector(cameraButtonAction), for: .touchUpInside)
        return button
    }()

    lazy var soundButton: CustomButton = {
        let button = CustomButton()
        button.image = audioDevice.displayIcon
        button.addTarget(self, action: #selector(soundButtonAction), for: .touchUpInside)
        return button
    }()

    /// Keeps the original sound button style; a transparent system route button receives taps and shows AVRoutePickerView.
    lazy var audioRoutePickerView: AVRoutePickerView = {
        let view = AVRoutePickerView()
        view.backgroundColor = .clear
        view.tintColor = .clear
        view.activeTintColor = .clear
        view.prioritizesVideoDevices = false
        return view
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
