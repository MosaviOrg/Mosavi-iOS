//
//  GroupCallingControlView.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit
import AVKit
import AVFoundation

class GroupCallingControlView: BaseView {

    enum DisplayType {
        case minimum
        case maximum
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        let y = SCREEN_HEIGHT - controlHeight
        self.frame = CGRect(x: 0, y: y, width: controlWidth, height: controlHeight)
        backgroundColor = .gray11
        updateCorners()
    }

    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: Layout

    private let controlWidth = SCREEN_WIDTH
    private let radius: CGFloat = 12.0
    private let switchButtonWH = 30.0
    private let minimumButtonWH = 44.0
    private let maximumButtonWH = 72.0

    private let buttonLROffset = 28.0

    private let buttonTBOffset = 16.0
    private let buttonTopPadding = 28.0
    private let buttonBottomPadding = 18.0

    private func updateCorners() {
        let path = UIBezierPath(roundedRect: bounds,
                                byRoundingCorners: [.topLeft, .topRight],
                                cornerRadii: CGSize(width: radius, height: radius))
        let mask = CAShapeLayer()
        mask.path = path.cgPath
        layer.mask = mask
    }

    var controlHeight: CGFloat {
        switch displayType {
        case .minimum:
            return minimumButtonWH + buttonTopPadding + buttonBottomPadding + SAFE_AREA_INSETS.bottom
        case .maximum:
            return maximumButtonWH * 2.0 + buttonTopPadding + buttonBottomPadding + buttonTBOffset + SAFE_AREA_INSETS.bottom
        }
    }

    var displayType: DisplayType = .minimum {
        didSet {
            UIView.animate(withDuration: 0.25) {
                self.updateUI()
                self.setNeedsLayout()
                self.layoutIfNeeded()
            } completion: { _ in
                if self.displayType == .minimum {
                    self.updateCorners()
                }
            }
        }
    }

    private func updateUI() {
        let y = SCREEN_HEIGHT - controlHeight
        self.frame = CGRect(x: 0, y: y, width: controlWidth, height: controlHeight)
        switch displayType {
        case .minimum:
            switchButton.transform = .identity
            updateUIToMinimum()
        case .maximum:
            switchButton.transform = CGAffineTransform(rotationAngle: .pi)
            updateUIToMaximum()
            updateCorners()
        }
    }

    private func updateUIToMaximum() {
        soundButton.snp.remakeConstraints { make in
            make.width.height.equalTo(maximumButtonWH)
            make.centerX.equalToSuperview()
            make.top.equalToSuperview().offset(buttonTopPadding)
        }
        microButton.snp.remakeConstraints { make in
            make.width.height.equalTo(maximumButtonWH)
            make.right.equalTo(soundButton.snp.left).offset(-buttonLROffset)
            make.centerY.equalTo(soundButton)
        }
        cameraButton.snp.remakeConstraints { make in
            make.width.height.equalTo(maximumButtonWH)
            make.left.equalTo(soundButton.snp.right).offset(buttonLROffset)
            make.centerY.equalTo(soundButton)
        }
        cancelButton.snp.remakeConstraints { make in
            make.width.height.equalTo(maximumButtonWH)
            make.centerX.equalToSuperview()
            make.top.equalTo(soundButton.snp.bottom).offset(buttonTBOffset)
        }
    }

    private func updateUIToMinimum() {
        soundButton.snp.remakeConstraints { make in
            make.width.height.equalTo(minimumButtonWH)
            make.centerX.equalToSuperview()
            make.top.equalToSuperview().offset(buttonTopPadding)
        }
        microButton.snp.remakeConstraints { make in
            make.width.height.equalTo(minimumButtonWH)
            make.right.equalTo(soundButton.snp.left).offset(-buttonLROffset)
            make.centerY.equalTo(soundButton)
        }
        cameraButton.snp.remakeConstraints { make in
            make.width.height.equalTo(minimumButtonWH)
            make.left.equalTo(soundButton.snp.right).offset(buttonLROffset)
            make.centerY.equalTo(soundButton)
        }
        cancelButton.snp.remakeConstraints { make in
            make.width.height.equalTo(minimumButtonWH)
            make.left.equalTo(cameraButton.snp.right).offset(buttonLROffset)
            make.centerY.equalTo(soundButton)
        }
    }

    // MARK: - Action

    var microEnable: Bool = true {
        didSet {
            microButton.image = microEnable ? .callControlMicroEnable : .callControlMicroDisable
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

    var cameraEnable: Bool = false {
        didSet {
            cameraButton.image = cameraEnable ? .callControlCameraEnable : .callControlCameraDisable
        }
    }

    @objc func switchButtonAction() {
        displayType = displayType == .minimum ? .maximum : .minimum
    }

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

    // MARK: - UI

    override func setupSubviews() {
        addSubview(switchButton)
        addSubview(microButton)
        addSubview(soundButton)
        addSubview(audioRoutePickerView)
        addSubview(cameraButton)
        addSubview(cancelButton)
        updateAudioRoutePickerAvailability()
    }

    override func buildConstraints() {
        updateUIToMinimum()
        audioRoutePickerView.snp.makeConstraints { make in
            make.edges.equalTo(soundButton)
        }
        switchButton.snp.makeConstraints { make in
            make.width.height.equalTo(switchButtonWH)
            let offset = minimumButtonWH * 1.5 + buttonLROffset * 2.0
            make.right.equalTo(self.snp.centerX).offset(-offset)
            let centerYOffset = minimumButtonWH / 2.0 + buttonBottomPadding + SAFE_AREA_INSETS.bottom
            make.centerY.equalTo(self.snp.bottom).offset(-centerYOffset)
        }
    }

    lazy var switchButton: CustomButton = {
        let button = CustomButton()
        button.image = .groupCallControlSwitch
        button.addTarget(self, action: #selector(switchButtonAction), for: .touchUpInside)
        return button
    }()

    lazy var microButton: CustomButton = {
        let button = CustomButton()
        button.image = .callControlMicroEnable
        button.addTarget(self, action: #selector(microButtonAction), for: .touchUpInside)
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

    lazy var cameraButton: CustomButton = {
        let button = CustomButton()
        button.image = cameraEnable ? .callControlCameraEnable : .callControlCameraDisable
        button.addTarget(self, action: #selector(cameraButtonAction), for: .touchUpInside)
        return button
    }()

    lazy var cancelButton: CustomButton = {
        let button = CustomButton()
        button.image = .callCancel72
        button.addTarget(self, action: #selector(cancelButtonAction), for: .touchUpInside)
        return button
    }()

}
