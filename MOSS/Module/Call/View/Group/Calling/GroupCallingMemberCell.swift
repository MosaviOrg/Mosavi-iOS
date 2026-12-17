//
//  GroupCallingMember.swift
//  MOSS
//

import MossClientUI
import MossClientNet
import MossKit
import SnapKit
import Lottie
import SDWebImage

struct GroupCallingMainMemberModel {
    enum Status: String {
        case calling
        case waiting
    }

    let pubkey: String
    let status: Status
    var name: String?
    var avatar: URL?
    /// The Stream video source currently displayable.
    var videoSource: StreamCallVideoSource?
    /// The current member's microphone track state.
    var microphoneEnabled = false
    /// This device's front camera needs horizontal mirroring.
    var isMirrored = false
}

class GroupCallingMemberCell: BaseCollectionViewCell {

    var model: GroupCallingMainMemberModel? {
        didSet {
            updateUI()
       }
    }

    private func updateUI() {
        guard let model else {
            imageView.image = .defaultAvatar
            nameLabel.text = ""
            videoView.isHidden = true
            voiceImageView.isHidden = true
            waitingMaskView.isHidden = true
            waitingLoadView.stop()
            return
        }
        let avatarURL = model.avatar
        imageView.sd_setImage(with: avatarURL, placeholderImage: .defaultAvatar)
        if let name = model.name, name.count > 6 {
            nameLabel.text = name.prefix(6) + "..."
        } else {
            nameLabel.text = model.name
        }
        updateStatus()
        updateVideo()
    }

    /// Refreshes the video, mirroring and mute icon in the list from the member model.
    private func updateVideo() {
        guard let model else {
            videoView.clear()
            voiceImageView.isHidden = true
            return
        }
        // When the track is empty, unbind the video; applies to waiting to join, camera off or page hidden.
        videoView.update(source: model.videoSource, isMirrored: model.isMirrored)
        // A waiting member has not entered the Stream call yet, so the microphone state is not shown.
        voiceImageView.isHidden = model.microphoneEnabled || model.status == .waiting
    }

    private func updateStatus() {
        guard let status = model?.status else {
            return
        }
        switch status {
        case .calling:
            videoView.isHidden = false
            waitingMaskView.isHidden = true
            waitingLoadView.stop()
        case .waiting:
            videoView.isHidden = true
            voiceImageView.isHidden = true
            waitingMaskView.isHidden = false
            waitingLoadView.play()
        }
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        videoView.clear()
        voiceImageView.isHidden = true
        waitingMaskView.isHidden = true
        waitingLoadView.stop()
    }

    // MARK: - UI

    override func layoutSubviews() {
        super.layoutSubviews()
        let layerHeight: CGFloat = 28.0
        let layerY = contentView.height - layerHeight - ChatCallBaseUI.Group.callingMemberBP
        labelBacklayer.frame = CGRect(x: 0, y: layerY, width: contentView.width, height: layerHeight)
    }

    override func setupSubviews() {
        contentView.addSubview(imageView)
        contentView.addSubview(cameraContainer)
        contentView.addSubview(videoView)

        contentView.addSubview(waitingMaskView)
        waitingMaskView.addSubview(waitingLoadView)

        contentView.layer.addSublayer(labelBacklayer)
        contentView.addSubview(nameLabel)
        contentView.addSubview(voiceImageView)
    }

    override func buildConstraints() {
        imageView.snp.makeConstraints { make in
            make.top.left.right.equalToSuperview()
            make.height.equalTo(imageView.snp.width)
        }
        cameraContainer.snp.makeConstraints { make in
            make.edges.equalTo(imageView)
        }
        videoView.snp.makeConstraints { make in
            make.edges.equalTo(imageView)
        }
        waitingMaskView.snp.makeConstraints { make in
            make.edges.equalTo(imageView)
        }
        waitingLoadView.snp.makeConstraints { make in
            make.center.equalTo(waitingMaskView)
            make.width.height.equalTo(waitingMaskView).multipliedBy(2.0 / 3.0)
        }
        nameLabel.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(4)
            make.bottom.equalTo(imageView.snp.bottom).offset(-4)
        }
        voiceImageView.snp.makeConstraints { make in
            make.width.height.equalTo(14.0)
            make.left.equalTo(nameLabel.snp.right).offset(6)
            make.centerY.equalTo(nameLabel)
        }
    }

    lazy var imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.backgroundColor = .gray6
        imageView.contentMode = .scaleAspectFill
        // Prevent aspect-fill image content from overflowing cell bounds.
        imageView.clipsToBounds = true
        return imageView
    }()

    lazy var cameraContainer: UIView = {
        return UIView()
    }()

    lazy var videoView: CallVideoRendererView = {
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

    lazy var nameLabel: UILabel = {
        let label = UILabel()
        label.textColor = .white100
        label.font = .pingFangSemibold(ofSize: .titleSmall)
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
}
