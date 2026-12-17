//
//  GroupCallWaitingViewController.swift
//  MOSS
//

import MossClientDB
import MossKit
import SnapKit

protocol GroupCallWaitingViewControllerDelegate: AnyObject {
    func waitingSwitchToPopupView()
    func waitingRefuseCall()
    func waitingAcceptCall()
}

class GroupCallWaitingViewController: UIViewController {

    weak var delegate: GroupCallWaitingViewControllerDelegate?

    let groupID: String
    let callerPubkey: String
    init(groupID: String, callerPubkey: String) {
        self.groupID = groupID
        self.callerPubkey = callerPubkey
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    var callerMetadata: UserMetadataEntity?
    var groupMetadata: GroupMetadataEntity?
    override func viewDidLoad() {
        super.viewDidLoad()
        view.bounds = .init(origin: .zero, size: SCREEN_SIZE)
        callerMetadata = UserMetadataOpr.shared.find(pubkey: callerPubkey)
        groupMetadata = GroupMetadataOpr.shared.find(id: groupID)
        setupSubviews()
        buildConstraints()
    }

    public func updateMembers(members: [GroupCallingMainMemberModel]?) {
        guard let members else { return }
        mainView.updateMemberView(members: members)
    }

    // MARK: - UI

    private func setupSubviews() {
        view.addSubview(backView)
        view.addSubview(mainView)
        view.addSubview(popupButton)
        view.addSubview(controlView)
    }

    private func buildConstraints() {
        backView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        mainView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        popupButton.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(ChatCallBaseUI.NavBar.lrOffset)
            make.top.equalToSuperview().offset(SAFE_AREA_INSETS.top + 10)
            make.width.height.equalTo(ChatCallBaseUI.NavBar.iconWH)
        }
        let bottomOffset = SAFE_AREA_INSETS.bottom + 24
        controlView.snp.makeConstraints { make in
            make.width.equalToSuperview()
            make.height.equalTo(ChatCallBaseUI.Control.iconWH)
            make.bottom.equalToSuperview().offset(-bottomOffset)
            make.centerX.equalToSuperview()
        }
    }

    lazy var backView: CallingCommonBackView = {
        let view = CallingCommonBackView(backImageURL: callerMetadata?.callAvatartURL)
        return view
    }()

    lazy var mainView: GroupCallWaitingMainView = {
        let name = groupMetadata?.groupName ?? ""
        let view = GroupCallWaitingMainView(groupName: name, callerMetadata: callerMetadata)
        return view
    }()

    lazy var popupButton: CustomButton = {
        let button = CustomButton()
        button.image = .callScaling24
        button.addActionBlock { [weak self] _ in
            self?.delegate?.waitingSwitchToPopupView()
        }
        return button
    }()

    lazy var controlView: GroupCallWaitingControlView = {
        let view = GroupCallWaitingControlView()
        view.cancelButtonCallback = { [weak self] in
            self?.delegate?.waitingRefuseCall()
        }
        view.acceptButtonCallback = { [weak self] in
            self?.delegate?.waitingAcceptCall()
        }
        return view
    }()
}
