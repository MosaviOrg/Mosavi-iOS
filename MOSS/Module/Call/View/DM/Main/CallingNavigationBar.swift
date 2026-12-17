//
//  CallingNavigationBar.swift
//  MOSS
//

import MossClientUI
import Foundation
import SnapKit
import MossKit

class CallingNavigationBar: BaseView {

    override init(frame: CGRect) {
        super.init(frame: frame)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        CallDLog("CallingNavigationBar deinit")
    }

    var scalingButtonAction: (() -> Void)?
    var cameraButtonAction: (() -> Void)?

    // MARK: - Timer

    private var timer: DispatchSourceTimer?
    /// Local timing start of the current call.
    private var callStartTime: Date?
    private var backgroundTask: UIBackgroundTaskIdentifier = .invalid

    /// Starts a new call timing cycle from the current time.
    func beginCall() {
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

    /// Recomputes the call duration, rounded up, from the current time and the call start.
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

    /// Stops timing and clears the call duration on the page.
    func stopAndClearTimer() {
        stopTimer()
        duration = nil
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
                durationLabel.text = String(format: "%02d:%02d", minutes, seconds)
            } else {
                durationLabel.text = nil
            }
        }
    }

    // MARK: - UI

    override func setupSubviews() {
        addSubview(scalingButton)
        addSubview(cameraButton)
        addSubview(durationLabel)
    }

    override func buildConstraints() {
        scalingButton.snp.makeConstraints { make in
            make.width.height.equalTo(ChatCallBaseUI.NavBar.iconWH)
            make.centerY.equalToSuperview()
            make.left.equalToSuperview().offset(ChatCallBaseUI.NavBar.lrOffset)
        }
        cameraButton.snp.makeConstraints { make in
            make.width.height.equalTo(ChatCallBaseUI.NavBar.iconWH)
            make.centerY.equalToSuperview()
            make.right.equalToSuperview().inset(ChatCallBaseUI.NavBar.lrOffset)
        }
        durationLabel.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
    }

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

    lazy var durationLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleMedium)
        label.textColor = .white100
        return label
    }()
}
