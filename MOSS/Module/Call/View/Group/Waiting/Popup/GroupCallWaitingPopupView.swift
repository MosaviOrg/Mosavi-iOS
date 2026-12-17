//
//  GroupCallWaitingPopupView.swift
//  MOSS
//

import MossClientUI
import MossClientNet
import MossClientDB
import MossKit
import SnapKit
import SDWebImage

protocol GroupCallWaitingPopupViewDelegate: AnyObject {
    func waitingPopupSwitchToMainView()
    func waitingPopupRefuseCall()
    func waitingPopupAcceptCall()
}

class GroupCallWaitingPopupView: BaseView {

    weak var delegate: GroupCallWaitingPopupViewDelegate?

    let groupID: String
    let callerPubkey: String
    init(groupID: String, callerPubkey: String) {
        self.groupID = groupID
        self.callerPubkey = callerPubkey
        super.init(frame: .zero)
        setupUI()
        fetchMetadata()
        setupGesture()
    }

    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupUI() {
        layer.cornerRadius = 10.0
        layer.masksToBounds = true
    }

    var callerMetadata: UserMetadataEntity?
    var groupMetadata: GroupMetadataEntity?
    private func fetchMetadata() {
        callerMetadata = UserMetadataOpr.shared.find(pubkey: callerPubkey)
        groupMetadata = GroupMetadataOpr.shared.find(id: groupID)

        let avatarURL = callerMetadata?.pictureURL
        backView.updateUI(backImageURL: avatarURL)
        callerAvatarView.sd_setImage(with: avatarURL, placeholderImage: .defaultAvatar)
        callerNameLabel.text = callerMetadata?.aliasUserName

        memberView.updateGroupName(groupName: groupMetadata?.groupName)
    }

    private func setupGesture() {
        let tap = UITapGestureRecognizer.gestureRecognizer { [weak self] _ in
            self?.delegate?.waitingPopupSwitchToMainView()
        }
        addGestureRecognizer(tap)
    }

    public func updateMembers(members: [GroupCallingMainMemberModel]?) {
        guard let members else { return }
        memberView.updateMemberView(members: members)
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

    // MARK: - UI

    private let avatarSize: CGFloat = 48
    private let iconSize: CGFloat = 40
    private let offset: CGFloat = 8
    private let tbOffset: CGFloat = 12

    override func setupSubviews() {
        addSubview(backView)
        addSubview(callerAvatarView)
        addSubview(labelView)
        labelView.addSubview(callerNameLabel)
        labelView.addSubview(descLabel)
        addSubview(refuseButton)
        addSubview(acceptButton)
        addSubview(memberView)
    }

    override func buildConstraints() {
        backView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        callerAvatarView.snp.makeConstraints { make in
            make.width.height.equalTo(avatarSize)
            make.top.equalToSuperview().offset(tbOffset)
            make.left.equalToSuperview().offset(offset)
        }
        acceptButton.snp.makeConstraints { make in
            make.width.height.equalTo(iconSize)
            make.right.equalToSuperview().offset(-offset)
            make.centerY.equalTo(callerAvatarView)
        }
        refuseButton.snp.makeConstraints { make in
            make.width.height.equalTo(iconSize)
            make.right.equalTo(acceptButton.snp.left).offset(-offset*2)
            make.centerY.equalTo(callerAvatarView)
        }
        labelView.snp.makeConstraints { make in
            make.left.equalTo(callerAvatarView.snp.right).offset(offset)
            make.right.equalTo(refuseButton.snp.left).offset(-offset)
            make.centerY.equalTo(callerAvatarView)
        }
        callerNameLabel.snp.makeConstraints { make in
            make.top.left.right.equalToSuperview()
        }
        descLabel.snp.makeConstraints { make in
            make.top.equalTo(callerNameLabel.snp.bottom).offset(4)
            make.bottom.left.right.equalToSuperview()
        }
        memberView.snp.makeConstraints { make in
            make.top.equalTo(callerAvatarView.snp.bottom).offset(offset)
            make.left.equalToSuperview().offset(offset)
            make.right.equalToSuperview().offset(-offset)
            make.bottom.equalToSuperview().offset(-tbOffset)
        }
    }

    lazy var backView: CallingCommonBackView = {
        let view = CallingCommonBackView(backImageURL: callerMetadata?.callAvatartURL)
        return view
    }()

    lazy var callerAvatarView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.layer.cornerRadius = 8
        imageView.layer.masksToBounds = true
        return imageView
    }()

    lazy var labelView: UIView = {
        return UIView()
    }()

    lazy var callerNameLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleSmall)
        label.textColor = .white100
        label.textAlignment = .left
        return label
    }()

    lazy var descLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .titleSmall)
        label.textColor = .white55
        label.textAlignment = .left
        label.text = "group_call_float_call_request_desc".localized
        return label
    }()

    lazy var refuseButton: CustomButton = {
        let button = CustomButton()
        button.image = .callCancel72
        button.addActionBlock { [weak self] _ in
            self?.delegate?.waitingPopupRefuseCall()
        }
        return button
    }()

    lazy var acceptButton: CustomButton = {
        let button = CustomButton()
        button.image = .callAccept72
        button.addActionBlock { [weak self] _ in
            self?.startAcceptingAnimation()
            self?.delegate?.waitingPopupAcceptCall()
        }
        return button
    }()

    lazy var memberView: GroupCallWaitingPopupMemberView = {
        let view = GroupCallWaitingPopupMemberView()
        return view
    }()
}
