//
//  CallingBackView.swift
//  MOSS
//

import MossClientUI
import MossClientNet
import Foundation
import SnapKit
import SDWebImage
import MossKit

class CallingBackView: BaseView {

    let metadata: ChatCallMetadataProtocol?
    /// Notifies the outer layer when main picture video availability changes, used to decide whether to enable auto-hide of the operation layer.
    var mainVideoAvailabilityDidChange: ((Bool) -> Void)?

    init(metadata: ChatCallMetadataProtocol?) {
        self.metadata = metadata
        let size = SCREEN_SIZE
        super.init(frame: .init(origin: .zero, size: size))
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func setupUI() {
        avatarImageView.sd_setImage(with: frontAvatarURL, placeholderImage: .defaultAvatar)
        nameLabel.text = metadata?.callName
    }

    var selfAvatarURL: URL? {
        if let userMetadata = AccountServiceInstance()?.userAccount?.metadata {
            return userMetadata.pictureURL
        } else {
            return nil
        }
    }

    var frontAvatarURL: URL? {
        return metadata?.callAvatartURL
    }

    var selfUserName: String? {
        if let userMetadata = AccountServiceInstance()?.userAccount?.metadata {
            return userMetadata.userName
        } else {
            return nil
        }
    }

    /// Whether this device's video is currently shown in the top-right thumbnail.
    private var selfVideoIsThumbnail = true
    /// Whether this device currently has a usable camera track.
    private var hasLocalVideo = false
    /// Whether the peer currently has a usable camera track.
    private var hasRemoteVideo = false

    /// Determines whether there is video only from the video track corresponding to the current main picture.
    var hasMainVideo: Bool {
        thumbIsSelf ? hasRemoteVideo : hasLocalVideo
    }

    var thumbIsSelf: Bool {
        get {
            selfVideoIsThumbnail
        }
        set {
            selfVideoIsThumbnail = newValue
            updateVideoViewLayout()
            notifyMainVideoAvailability()
        }
    }

    func switchThumbView() {
        if thumbIsSelf {
            backView.updateUI(backImageURL: selfAvatarURL)
            avatarImageView.sd_setImage(with: selfAvatarURL, placeholderImage: .defaultAvatar)
            nameLabel.text = selfUserName

            thumbView.updateUI(backImageURL: metadata?.callAvatartURL)
            thumbIsSelf = false
        } else {
            backView.updateUI(backImageURL: metadata?.callAvatartURL)
            avatarImageView.sd_setImage(with: metadata?.callAvatartURL, placeholderImage: .defaultAvatar)
            nameLabel.text = metadata?.callName

            thumbView.updateUI(backImageURL: selfAvatarURL)
            thumbIsSelf = true
        }
    }

    // MARK: - Stream Video

    private func updateVideoViewLayout() {
        if thumbIsSelf {
            insertSubview(videoView, belowSubview: thumbView)
            thumbView.addSubview(localVideoView)
        } else {
            insertSubview(localVideoView, belowSubview: thumbView)
            thumbView.addSubview(videoView)
        }
        localVideoView.snp.remakeConstraints { make in
            make.edges.equalToSuperview()
        }
        videoView.snp.remakeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    /// After the main and secondary pictures swap or the track changes, syncs whether the current main picture has video.
    private func notifyMainVideoAvailability() {
        mainVideoAvailabilityDidChange?(hasMainVideo)
    }

    private var localVideoView = CallVideoRendererView()
    /// Updates this device's Stream video and front camera mirror state.
    func updateLocalVideo(source: StreamCallVideoSource?, isMirrored: Bool) {
        // A Mac has a landscape screen, so video defaults to fit mode to avoid being cropped.
        let contentMode: UIView.ContentMode = UIDevice.isMac ? .scaleAspectFit : .scaleAspectFill
        localVideoView.update(source: source, contentMode: contentMode, isMirrored: isMirrored)
        hasLocalVideo = source != nil
        updateVideoViewLayout()
        notifyMainVideoAvailability()
    }

    private var videoView = CallVideoRendererView()
    /// Updates the remote Stream video.
    func updateRemoteVideo(source: StreamCallVideoSource?) {
        // A Mac has a landscape screen, so video defaults to fit mode to avoid being cropped.
        let contentMode: UIView.ContentMode = UIDevice.isMac ? .scaleAspectFit : .scaleAspectFill
        videoView.update(source: source, contentMode: contentMode)
        hasRemoteVideo = source != nil
        updateVideoViewLayout()
        notifyMainVideoAvailability()
    }

    // MARK: - Subview

    override func setupSubviews() {
        addSubview(backView)
        addSubview(avatarImageView)
        addSubview(nameLabel)
        addSubview(thumbView)
    }

    override func buildConstraints() {
        backView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        thumbView.snp.makeConstraints { make in
            let topOffset = ChatCallBaseUI.NavBar.height + SAFE_AREA_INSETS.top
            make.width.equalTo(ChatCallBaseUI.Calling.popupWidth)
            make.height.equalTo(ChatCallBaseUI.Calling.popupHeight)
            make.top.equalToSuperview().offset(topOffset)
            make.right.equalToSuperview().inset(ChatCallBaseUI.Calling.lrPadding)
        }
        avatarImageView.snp.makeConstraints { make in
            make.width.height.equalTo(88.0)
            make.centerX.equalToSuperview()
            make.top.equalToSuperview().offset(SAFE_AREA_INSETS.top + 170.0)
        }
        nameLabel.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(avatarImageView.snp.bottom).offset(8.0)
            make.horizontalEdges.equalToSuperview().inset(16.0)
        }
    }

    lazy var backView: CallingCommonBackView = {
        let backView = CallingCommonBackView(backImageURL: frontAvatarURL)
        return backView
    }()

    lazy var thumbView: CallingThumbView = {
        let view = CallingThumbView(backImageURL: selfAvatarURL)
        view.viewTapAction = { [weak self] in
            self?.switchThumbView()
        }
        return view
    }()

    lazy var avatarImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.layer.cornerRadius = 8.0
        imageView.layer.masksToBounds = true
        return imageView
    }()

    lazy var nameLabel: UILabel = {
        let label = UILabel()
        label.textColor = .white
        label.font = .pingFangMedium(ofSize: .titleExtraLarge)
        label.numberOfLines = 0
        label.textAlignment = .center
        return label
    }()
}
