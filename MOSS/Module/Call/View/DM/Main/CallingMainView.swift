//
//  CallingMainView.swift
//  MOSS
//

import MossClientUI
import Foundation
import SnapKit
import MossKit

class CallingMainViewController: UIViewController {
    private var callingMainView: CallingMainView!

    init(callingMainView: CallingMainView) {
        super.init(nibName: nil, bundle: nil)
        self.callingMainView = callingMainView
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }

    override func loadView() {
        self.view = callingMainView
    }
}

class CallingMainView: BaseView {

    weak var delegate: CallingMainViewDelegate?

    let selfIsCaller: Bool
    let initIsVideo: Bool?
    var metadata: ChatCallMetadataProtocol?
    init(
        selfIsCaller: Bool,
        initIsVideo: Bool?,
        metadata: ChatCallMetadataProtocol?,
        initCalling: Bool = false
    ) {
        self.selfIsCaller = selfIsCaller
        self.initIsVideo = initIsVideo
        self.metadata = metadata
        let size = SCREEN_SIZE
        super.init(frame: .init(origin: .zero, size: size))
        setupNavBar()
        setupControl()
        if initCalling {
            beginCalling()
        } else {
            beginWaiting()
        }
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        CallDLog("CallingMainView deinit")
        controlAutoHideController.stop()
        navigationBar.stopTimer()
    }

    func beginWaiting() {
        controlAutoHideController.beginWaiting()
        setupWaitingView()
    }

    func beginCalling() {
        setupCallingView()
        navigationBar.beginCall()
        controlView.beginCall()
        controlAutoHideController.beginCalling()
    }

    /// When switching between full screen and popup, syncs the activation state of the auto-hide feature.
    func setControlAutoHideActive(_ active: Bool) {
        controlAutoHideController.setActive(active)
    }

    /// When the page is cleaned up, stops auto-hide and invalidates all late callbacks.
    func stopControlAutoHide() {
        controlAutoHideController.stop()
    }

    // MARK: - Setup

    var waitingBackView: CallWaitingBackView?
    private func setupWaitingView() {
        if let waitingBackView {
            waitingBackView.removeFromSuperview()
            self.waitingBackView = nil
        }
        let waitingBackView = CallWaitingBackView(metadata: metadata)
        insertSubview(waitingBackView, belowSubview: navigationBar)
        waitingBackView.updateCameraPreview(enabled: initIsVideo ?? false, cameraPosition: .front)
        self.waitingBackView = waitingBackView
    }

    var callingBackView: CallingBackView?
    private func setupCallingView() {
        // remove waiting view
        waitingBackView?.updateCameraPreview(enabled: false, cameraPosition: .front)
        waitingBackView?.removeFromSuperview()
        waitingBackView = nil

        // setup calling view
        if let callingBackView {
            callingBackView.removeFromSuperview()
            self.callingBackView = nil
        }
        let callingBackView = CallingBackView(metadata: metadata)
        callingBackView.mainVideoAvailabilityDidChange = { [weak self] hasMainVideo in
            self?.controlAutoHideController.updateMainVideoAvailability(hasMainVideo)
        }
        insertSubview(callingBackView, belowSubview: navigationBar)
        self.callingBackView = callingBackView
        controlAutoHideController.updateMainVideoAvailability(callingBackView.hasMainVideo)
    }

    private func setupNavBar() {
        navigationBar.scalingButtonAction = { [weak self] in
            self?.delegate?.switchMainViewDisplayType()
        }
        navigationBar.cameraButtonAction = { [weak self] in
            self?.delegate?.mainViewSwitchCameraPosition()
        }
    }

    private func setupControl() {
        controlView.cancelButtonCallback = { [weak self] in
            self?.delegate?.mainViewCancelCall()
        }
        controlView.acceptButtonCallback = { [weak self] in
            self?.delegate?.mainViewAcceptCall()
        }
        controlView.microButtonCallback = { [weak self] enable in
            self?.delegate?.mainViewEnableMicro(enable: enable)
        }
        controlView.cameraButtonCallback = { [weak self] enable in
            self?.delegate?.mainViewEnableCamera(enable: enable)
        }
        controlView.soundButtonCallback = { [weak self] in
            self?.delegate?.mainViewSoundClicked()
        }
    }

    // MARK: - UI

    override func setupSubviews() {
        addSubview(navigationBar)
        addSubview(controlView)
        // After subviews are mounted, initialize the controller and register the full-page tap gesture in one place.
        _ = controlAutoHideController
    }

    override func buildConstraints() {
        navigationBar.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(SAFE_AREA_INSETS.top)
            make.left.right.equalToSuperview()
            make.height.equalTo(ChatCallBaseUI.NavBar.height)
        }

        controlView.snp.makeConstraints { make in
            make.bottom.equalToSuperview().offset(-ChatCallBaseUI.Control.bottomPadding)
            make.left.right.equalToSuperview()
            make.height.equalTo(ChatCallBaseUI.Control.height)
        }
    }

    lazy var navigationBar: CallingNavigationBar = {
        let bar = CallingNavigationBar()
        return bar
    }()

    lazy var controlView: CallingBottomControlView = {
        let view = CallingBottomControlView(selfIsCaller: selfIsCaller, initCameraEnable: initIsVideo ?? false)
        return view
    }()

    /// Separates the state, timing and gestures of auto-hide from the main view layout.
    private lazy var controlAutoHideController: CallingMainControlAutoHideController = {
        CallingMainControlAutoHideController(
            containerView: self,
            navigationBar: navigationBar,
            controlView: controlView
        )
    }()
}
