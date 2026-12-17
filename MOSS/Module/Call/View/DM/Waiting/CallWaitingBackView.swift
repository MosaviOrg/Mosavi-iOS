//
//  CallWaitingBackView.swift
//  MOSS
//

import MossClientUI
import MossClientNet
import Foundation
import SnapKit
import SDWebImage
import AVFoundation
import MossKit

class CallWaitingBackView: BaseView {

    let metadata: ChatCallMetadataProtocol?
    init(metadata: ChatCallMetadataProtocol?) {
        self.metadata = metadata
        let size = SCREEN_SIZE
        super.init(frame: .init(origin: .zero, size: size))
        updateUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func updateUI() {
        avatarImageView.sd_setImage(with: metadata?.callAvatartURL, placeholderImage: .defaultAvatar)
        nameLabel.text = metadata?.callName
    }

    // MARK: - Camera

    private var cameraView: CallWaitingCameraView?

    /// Updates the pre-join preview from the Session's camera target, reusing the current capture session on repeated refresh.
    func updateCameraPreview(enabled: Bool, cameraPosition: CallCameraPosition) {
        if enabled {
            // Independent capture and the Stream track are mutually exclusive; unbind the track before the waiting page previews again.
            streamVideoView.clear()
            let targetPosition: AVCaptureDevice.Position = cameraPosition == .front ? .front : .back
            if let cameraView {
                cameraView.updateCameraPosition(targetPosition)
                return
            }
            let cameraView = CallWaitingCameraView(cameraPosition: targetPosition)
            cameraView.frame = self.bounds
            addSubview(cameraView)
            self.cameraView = cameraView
        } else {
            cameraView?.stopCamera()
            cameraView?.removeFromSuperview()
            cameraView = nil
        }
    }

    /// Clears the picture when the camera is off, and when on, switches only after Stream video is available.
    func updateStreamVideo(source: StreamCallVideoSource?, cameraEnabled: Bool, cameraPosition: CallCameraPosition) {
        // While the camera is still on and Stream video has not yet arrived, keep the existing preview.
        if cameraEnabled, source == nil, cameraView != nil {
            return
        }
        // When the camera is off pass nil, to clear the Stream picture.
        let displayedSource = cameraEnabled ? source : nil
        let contentMode: UIView.ContentMode = UIDevice.isMac ? .scaleAspectFit : .scaleAspectFill
        let isMirrored = cameraPosition == .front
        streamVideoView.update(source: displayedSource, contentMode: contentMode, isMirrored: isMirrored)
        // When the camera is turned off or switched to Stream, stop and remove the independent preview.
        updateCameraPreview(enabled: false, cameraPosition: cameraPosition)
    }

    // MARK: - UI

    override func setupSubviews() {
        addSubview(backView)
        addSubview(avatarImageView)
        addSubview(nameLabel)
        addSubview(streamVideoView)
    }

    override func buildConstraints() {
        streamVideoView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        backView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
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

    /// Shows this device's video from the current media Provider during the join wait.
    private lazy var streamVideoView: CallVideoRendererView = {
        let view = CallVideoRendererView()
        view.isHidden = true
        return view
    }()

    lazy var backView: CallingCommonBackView = {
        var backImageURL: URL?
        if let userMetadata = AccountServiceInstance()?.userAccount?.metadata {
            backImageURL = userMetadata.pictureURL
        }
        let backView = CallingCommonBackView(backImageURL: backImageURL)
        return backView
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
