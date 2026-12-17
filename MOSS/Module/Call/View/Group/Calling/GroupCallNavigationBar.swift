//
//  GroupCallNavigationBar.swift
//  MOSS
//

import MossClientUI
import Foundation
import MossKit
import SnapKit

protocol GroupCallNavigationBarDelegate: AnyObject {
    func callingDurationTextUpdated(text: String?)
}

class GroupCallNavigationBar: BaseView {

    weak var delegate: GroupCallNavigationBarDelegate?

    override init(frame: CGRect) {
        super.init(frame: frame)
    }

    deinit {
        CallDLog("GroupCallNavigationBar deinit")
    }

    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    var scalingButtonAction: (() -> Void)?
    var cameraButtonAction: (() -> Void)?
    var addMemberButtonAction: (() -> Void)?

    // MARK: - Timer

    private var timer: DispatchSourceTimer?
    /// Local timing start of the current group call.
    private var callStartTime: Date?
    private var backgroundTask: UIBackgroundTaskIdentifier = .invalid

    /// Starts a new group call timing cycle from the current time.
    func beginCalling() {
        stopTimer()
        callStartTime = Date()
        duration = 0
        startTimer()
    }

    /// Creates a local timer that refreshes every second and fires immediately the first time.
    private func startTimer() {
        backgroundTask = UIApplication.shared.beginBackgroundTask {
            self.endBackgroundTask()
        }

        let queue = DispatchQueue(label: "com.calling.timer", attributes: .concurrent)
        timer = DispatchSource.makeTimerSource(queue: queue)
        timer?.schedule(deadline: .now(), repeating: 1.0)
        timer?.setEventHandler { [weak self] in
            DispatchQueue.main.async {
                self?.updateDuration()
            }
        }
        timer?.resume()
    }

    /// Recomputes the call duration, rounded up, from the current time and the group call start.
    private func updateDuration() {
        guard let callStartTime else {
            return
        }
        duration = ceil(Date().timeIntervalSince(callStartTime))
    }

    /// Stops the current timing cycle and invalidates late refresh events.
    func stopTimer() {
        timer?.cancel()
        timer = nil
        callStartTime = nil
        endBackgroundTask()
    }

    private func endBackgroundTask() {
        if backgroundTask != .invalid {
            UIApplication.shared.endBackgroundTask(backgroundTask)
            backgroundTask = .invalid
        }
    }

    var duration: TimeInterval? {
        didSet {
            if let duration {
                let minutes = Int(duration) / 60
                let seconds = Int(duration) % 60
                titleLabel.text = String(format: "%02d:%02d", minutes, seconds)
                delegate?.callingDurationTextUpdated(text: titleLabel.text)
            } else {
                titleLabel.text = "\("video_call_float_waiting".localized)..."
            }
        }
    }

    // MARK: - UI

    override func setupSubviews() {
        addSubview(titleLabel)
        addSubview(scalingButton)
        addSubview(cameraButton)
        addSubview(addMemberButton)
    }

    override func buildConstraints() {
        titleLabel.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
        scalingButton.snp.makeConstraints { make in
            make.width.height.equalTo(ChatCallBaseUI.NavBar.iconWH)
            make.centerY.equalToSuperview()
            make.left.equalToSuperview().offset(ChatCallBaseUI.NavBar.lrOffset)
        }
        addMemberButton.snp.makeConstraints { make in
            make.width.height.equalTo(ChatCallBaseUI.NavBar.iconWH)
            make.centerY.equalToSuperview()
            make.right.equalToSuperview().inset(ChatCallBaseUI.NavBar.lrOffset)
        }
        cameraButton.snp.makeConstraints { make in
            make.width.height.equalTo(ChatCallBaseUI.NavBar.iconWH)
            make.centerY.equalToSuperview()
            make.right.equalTo(addMemberButton.snp.left).offset(-8)
        }
    }

    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleMedium)
        label.textColor = .white100
        label.text = "\("video_call_float_waiting".localized)..."
        return label
    }()

    lazy var scalingButton: CustomButton = {
        let button = CustomButton()
        button.image = .callScaling24
        button.hitTestEdgeInsets = .init(top: -8, left: -8, bottom: -8, right: -8)
        button.addActionBlock { [weak self] _ in
            self?.scalingButtonAction?()
        }
        return button
    }()

    lazy var cameraButton: CustomButton = {
        let button = CustomButton()
        button.image = .callCameraPosition24
        button.hitTestEdgeInsets = .init(top: -8, left: -8, bottom: -8, right: -8)
        button.addActionBlock { [weak self] _ in
            self?.cameraButtonAction?()
        }
        return button
    }()

    lazy var addMemberButton: CustomButton = {
        let button = CustomButton()
        button.image = .callAddMember24
        button.hitTestEdgeInsets = .init(top: -8, left: -8, bottom: -8, right: -8)
        button.addActionBlock { [weak self] _ in
            self?.addMemberButtonAction?()
        }
        return button
    }()
}
