//
//  ChannelQRCodeContainer.swift
//  MOSS
//

import MossClientNet
import MossClientDB
import MossKit
import SnapKit

final class ChannelQRCodeContainer: QRCodeContainer {
    override init(frame: CGRect) {
        super.init(frame: frame)
        nameLabel.textAlignment = .center
        nameLabel.numberOfLines = 2
        tipLabel.numberOfLines = 0
        tipLabel.textAlignment = .center
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public func updateUI(metadata: ChannelMetadataEntity?) {
        guard let metadata else {
            avatarImageView.setLocalImage(nil, scene: .channel)
            nameLabel.text = nil
            qrcodeImageView.image = nil
            tipLabel.text = nil
            return
        }
        avatarImageView.channelAvatarURL = metadata.avatarURL
        nameLabel.text = "\("channel_create_channel_name_input_label".localized): \(metadata.name)"

        updateQRCodeImage(channelId: metadata.id)
        tipLabel.text = "channel_profile_qr_code_scan_version_required_tip".localized
    }

    private func updateQRCodeImage(channelId: String?) {
        // mosavi://channel?channelId=abcdef
        guard let channelId = channelId?.trimmed, channelId.isEmpty == false else {
            qrcodeImageView.image = nil
            return
        }
        let query = "\(QRCODE_PREFIX)://\(QRCODE_CHANNEL_APPLY)?\(QRCODE_CHANNEL_Id)=\(channelId)"
        qrcodeImageView.image = UIImage.QRCodeImage(query, scale: 8.0)
    }

    // MARK: - Subview

    override func setupSubviews() {
        addSubview(avatarImageView)
        addSubview(nameLabel)
        addSubview(qrcodeImageView)
        addSubview(tipLabel)
    }

    override func buildConstraints() {
        qrcodeImageView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.centerY.equalToSuperview().offset(16.0)
            make.horizontalEdges.equalToSuperview().inset(QRCodeBaseUI.LRPadding)
            make.height.equalTo(qrcodeImageView.snp.width)
        }
        nameLabel.snp.makeConstraints { make in
            make.bottom.equalTo(qrcodeImageView.snp.top).offset(-QRCodeBaseUI.QRCodePadding)
            make.centerX.equalTo(qrcodeImageView)
            make.width.equalTo(qrcodeImageView)
        }
        avatarImageView.snp.makeConstraints { make in
            make.bottom.equalTo(nameLabel.snp.top).offset(-QRCodeBaseUI.QRCodePadding)
            make.centerX.equalTo(qrcodeImageView)
            make.width.height.equalTo(QRCodeBaseUI.avatarWH)
        }
        tipLabel.snp.makeConstraints { make in
            make.top.equalTo(qrcodeImageView.snp.bottom).offset(12.0)
            make.width.centerX.equalTo(qrcodeImageView)
        }
    }
}
