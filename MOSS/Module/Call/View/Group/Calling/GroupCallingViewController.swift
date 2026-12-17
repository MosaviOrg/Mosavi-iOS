//
//  GroupCallingViewController.swift
//  MOSS
//

import MossClientDB
import MossKit
import SnapKit

protocol GroupCallingViewControllerDelegate: AnyObject {
    @MainActor func callingSwitchToPopupView()

    func callingDurationTextUpdated(text: String?)

    func callingSwitchCamera()
    func callingAddMember()

    func callingEnableMicro(enable: Bool)
    func callingEnableCamera(enable: Bool)
    func callingSwitchSound()

    func callingEndCall()
}

class GroupCallingViewController: UIViewController {

    weak var delegate: GroupCallingViewControllerDelegate?

    let groupID: String
    let callerPubkey: String
    /// Business pubkey of the currently logged-in account, used to initialize the main picture member.
    let localPubkey: String

    init(groupID: String, callerPubkey: String, localPubkey: String) {
        self.groupID = groupID
        self.callerPubkey = callerPubkey
        self.localPubkey = localPubkey
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        CallDLog("GroupCallingViewController deinit")
        navigationBar.stopTimer()
    }

    var callerMetadata: UserMetadataEntity?
    override func viewDidLoad() {
        super.viewDidLoad()
        view.bounds = .init(origin: .zero, size: SCREEN_SIZE)
        callerMetadata = UserMetadataOpr.shared.find(pubkey: callerPubkey)
        setupSubviews()
        buildConstraints()
        setupActions()
    }

    public func beginCalling() {
        mainView.beginCalling()
        navigationBar.beginCalling()
    }

    // MARK: - Action

    private func setupActions() {
        navigationBar.scalingButtonAction = { [weak self] in
            self?.delegate?.callingSwitchToPopupView()
        }
        navigationBar.cameraButtonAction = { [weak self] in
            self?.delegate?.callingSwitchCamera()
        }
        navigationBar.addMemberButtonAction = { [weak self] in
            self?.delegate?.callingAddMember()
        }
        controlView.microButtonCallback = { [weak self] enable in
            self?.delegate?.callingEnableMicro(enable: enable)
        }
        controlView.cameraButtonCallback = { [weak self] enable in
            self?.delegate?.callingEnableCamera(enable: enable)
        }
        controlView.soundButtonCallback = { [weak self] in
            self?.delegate?.callingSwitchSound()
        }
        controlView.cancelButtonCallback = { [weak self] in
            self?.delegate?.callingEndCall()
        }
    }

    // MARK: - UI

    func setupSubviews() {
        view.addSubview(backView)
        view.addSubview(navigationBar)
        view.addSubview(mainView)
        view.addSubview(controlView)
    }

    func buildConstraints() {
        backView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        navigationBar.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(SAFE_AREA_INSETS.top)
            make.left.right.equalToSuperview()
            make.height.equalTo(ChatCallBaseUI.NavBar.height)
        }
        mainView.snp.makeConstraints { make in
            make.top.equalTo(navigationBar.snp.bottom)
            make.left.right.equalToSuperview()
            make.height.equalTo(mainView.snp.width).offset(ChatCallBaseUI.Group.callingMemberWH)
        }
    }

    lazy var backView: CallingCommonBackView = {
        let view = CallingCommonBackView(backImageURL: callerMetadata?.callAvatartURL)
        return view
    }()

    lazy var navigationBar: GroupCallNavigationBar = {
        let navigationBar = GroupCallNavigationBar()
        navigationBar.delegate = self
        return navigationBar
    }()

    lazy var mainView: GroupCallingMainView = {
        // init main pubkey is current user
        let view = GroupCallingMainView(groupID: groupID, mainPubkey: localPubkey)
        return view
    }()

    lazy var controlView: GroupCallingControlView = {
        let controlView = GroupCallingControlView()
        return controlView
    }()
}

extension GroupCallingViewController: GroupCallNavigationBarDelegate {
    func callingDurationTextUpdated(text: String?) {
        delegate?.callingDurationTextUpdated(text: text)
    }
}
