//
//  GroupCallingMainView.swift
//  MOSS
//

import MossClientUI
import MossClientNet
import MossKit
import SnapKit
import SDWebImage
import Lottie

class GroupCallingMainView: BaseView {

    let groupID: String
    let initMainPubkey: String // init pubkey is current user
    init(groupID: String, mainPubkey: String) {
        self.groupID = groupID
        self.initMainPubkey = mainPubkey
        super.init(frame: .zero)
        updateMainView(pubkey: mainPubkey)
    }

    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    var isCalling: Bool = false
    public func beginCalling() {
        isCalling = true
        removeCameraView()
    }

    // MARK: - Data

    private(set) var mainPubkey: String?
    private(set) var members: [GroupCallingMainMemberModel] = []

    var mainMember: GroupCallingMainMemberModel? {
        return members.first { $0.pubkey == mainPubkey }
    }

    var filterMembers: [GroupCallingMainMemberModel] {
        return members.filter { $0.pubkey != mainPubkey }
    }

    /// Allows clearing the selected member, to support the server returning an empty list.
    func updateMainView(pubkey: String?) {
        self.mainPubkey = pubkey
        updateUI()
        if pubkey == initMainPubkey {
            cameraBackView = self.mainCameraContainer
        }
    }

    func updateMembers(members: [GroupCallingMainMemberModel]?) {
        guard let members = members else { return }
        // The page model already contains Stream video and microphone state, so directly replace the current member snapshot.
        self.members = members
        updateUI()
    }

    private func updateUI() {
        guard let mainMember else {
            // An empty list releases old avatar requests and video bindings, and removes old members from the list.
            mainImageView.sd_cancelCurrentImageLoad()
            mainImageView.image = nil
            mainVideoView.clear()
            removeCameraView()
            mainVideoView.isHidden = true
            voiceImageView.isHidden = true
            waitingMaskView.isHidden = true
            waitingLoadView.stop()
            mainLabel.text = ""
            memberView.reloadData()
            return
        }

        mainImageView.sd_setImage(with: mainMember.avatar, placeholderImage: .defaultAvatar)
        mainLabel.text = mainMember.name
        if let name = mainMember.name, name.count > 6 {
            mainLabel.text = name.prefix(12) + "..."
        } else {
            mainLabel.text = mainMember.name
        }

        updateStatus()
        updateVideo()
        memberView.reloadData()
    }

    private func updateStatus() {
        guard let status = mainMember?.status else {
            return
        }
        switch status {
        case .calling:
            mainVideoView.isHidden = false
            waitingMaskView.isHidden = true
            waitingLoadView.stop()
        case .waiting:
            mainVideoView.isHidden = true
            voiceImageView.isHidden = true
            waitingMaskView.isHidden = false
            waitingLoadView.play()
        }
    }

    // MARK: - Camera

    /// The super view that camera view should added to
    var cameraBackView: UIView? {
        didSet {
            setupCameraView()
        }
    }
    var cameraView: CallWaitingCameraView?

    // MARK: - UI

    override func layoutSubviews() {
        super.layoutSubviews()
        let layerHeight: CGFloat = 54.0
        let layerY = mainView.bounds.height - layerHeight
        labelBacklayer.frame = .init(x: 0, y: layerY, width: mainView.bounds.width, height: layerHeight)
    }

    override func setupSubviews() {
        addSubview(mainView)
        mainView.addSubview(mainImageView)
        mainView.addSubview(mainCameraContainer)
        mainView.addSubview(mainVideoView)

        mainView.addSubview(waitingMaskView)
        waitingMaskView.addSubview(waitingLoadView)

        mainView.layer.addSublayer(labelBacklayer)
        mainView.addSubview(mainLabel)
        mainView.addSubview(voiceImageView)
        addSubview(memberView)
    }

    override func buildConstraints() {
        mainView.snp.makeConstraints { make in
            if UIDevice.isMac {
                make.top.centerX.equalToSuperview()
                make.width.height.equalTo(480.0)
            } else {
                make.top.left.right.equalToSuperview()
                make.height.equalTo(mainView.snp.width)
            }
        }
        mainImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        mainCameraContainer.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        mainVideoView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        waitingMaskView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        waitingLoadView.snp.makeConstraints { make in
            make.center.equalTo(waitingMaskView)
            make.width.height.equalTo(waitingMaskView).multipliedBy(2.0 / 3.0)
        }
        mainLabel.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(4)
            make.bottom.equalToSuperview().offset(-14)
        }
        voiceImageView.snp.makeConstraints { make in
            make.width.height.equalTo(24.0)
            make.left.equalTo(mainLabel.snp.right).offset(6)
            make.centerY.equalTo(mainLabel)
        }
        memberView.snp.makeConstraints { make in
            make.top.equalTo(mainView.snp.bottom)
            make.left.right.equalToSuperview()
            make.height.equalTo(ChatCallBaseUI.Group.callingMemberWH + ChatCallBaseUI.Group.callingMemberBP)
        }
    }

    lazy var mainView: UIView = {
        return UIView()
    }()

    lazy var mainImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        return imageView
    }()

    lazy var mainCameraContainer: UIView = {
        return UIView()
    }()

    lazy var mainVideoView: CallVideoRendererView = {
        return CallVideoRendererView()
    }()

    lazy var labelBacklayer: CAGradientLayer = {
        let layer = CAGradientLayer()
        layer.colors = [UIColor.clear.cgColor, UIColor.gray11.withAlphaComponent(0.5).cgColor]
        layer.locations = [0.0, 1.0]
        layer.startPoint = CGPoint(x: 0.5, y: 0.0)
        layer.endPoint = CGPoint(x: 0.5, y: 1.0)
        return layer
    }()

    lazy var mainLabel: UILabel = {
        let label = UILabel()
        label.textColor = .white100
        label.font = .pingFangSemibold(ofSize: .titleLarge)
        label.lineBreakMode = .byTruncatingTail
        return label
    }()

    lazy var voiceImageView: UIImageView = {
        let imageView = UIImageView(image: .callVoiceMute24)
        imageView.isHidden = true
        return imageView
    }()

    lazy var waitingMaskView: UIView = {
        let view = UIView()
        view.backgroundColor = .black70
        return view
    }()

    lazy var waitingLoadView: LottieAnimationView = {
        let filePath: String! = Bundle.main.path(forResource: "group_call_waiting", ofType: "json")
        let view = LottieAnimationView(filePath: filePath)
        view.loopMode = .loop
        view.contentMode = .scaleAspectFit
        return view
    }()

    internal let cellIdentifier = GroupCallingMemberCell.cellIdentifier
    lazy var memberView: UICollectionView = {
        let cellWH = ChatCallBaseUI.Group.callingMemberWH
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.minimumLineSpacing = 0
        layout.minimumInteritemSpacing = 0
        layout.itemSize = CGSize(width: cellWH, height: cellWH + ChatCallBaseUI.Group.callingMemberBP)

        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.showsHorizontalScrollIndicator = true
        collectionView.backgroundColor = .clear
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.register(GroupCallingMemberCell.self, forCellWithReuseIdentifier: cellIdentifier)
        return collectionView
    }()
}
