//
//  GroupQRCodeContainer.swift
//  MOSS
//

import MossClientNet
import MossClientDB
import MossKit
import SnapKit

class GroupQRCodeContainer: QRCodeContainer {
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

    public func updateUI(metadata: GroupMetadataEntity?) {
        guard let metadata else {
            avatarImageView.setLocalImage(nil, scene: .group)
            nameLabel.text = nil
            qrcodeImageView.image = nil
            tipLabel.text = nil
            return
        }
        avatarImageView.groupAvatarURL = metadata.avatarURL
        nameLabel.text = "contacts_group_chats_title".localized + ": " + (metadata.name ?? "")

        updateQRCodeImage(metadata: metadata)

        let currentDate = Date()
        let calendar = Calendar.current
        if let futureDate = calendar.date(byAdding: .day, value: 7, to: currentDate) {
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = DateFormatter.dateFormat(fromTemplate: "MMMd", options: 0, locale: Locale.current)

            let formattedDate = dateFormatter.string(from: futureDate)
            tipLabel.text = "group_detail_QR_code_valid_date".localized + " (\(formattedDate)), " + "group_detail_QR_code_update".localized
        }
    }

    private func updateQRCodeImage(metadata: GroupMetadataEntity?) {
        // mosavi://group?groupId=12345&name=MyGroup&picture=http://example.com/pic.png&createdAt=123456&version=1.8.0
        guard let metadata else {
            qrcodeImageView.image = nil
            return
        }
        var query = "\(QRCODE_PREFIX)://\(QRCODE_GROUP_APPLY)?"
        query += "\(QRCODE_GROUP_Id)=\(metadata.id)&"
        query += "\(QRCODE_GROUP_Name)=\(metadata.name ?? "")&"
        if let avatarURL = metadata.avatarURL {
            query += "\(QRCODE_GROUP_Picture)=\(avatarURL.absoluteString)&"
        } else {
            query += "\(QRCODE_GROUP_Picture)=\"\"&"
        }
        let date = Date().currentTimestamp
        query += "\(QRCODE_GROUP_CreatedAt)=\(date)"
        if let pubkey = AccountServiceInstance()?.loginPubkey {
            query += "&\(QRCODE_GROUP_SharedPubkey)=\(pubkey)"
        }
        let sigText = "\(metadata.id)\(date)\(metadata.version)".sha256
        if let keypair = AccountServiceInstance()?.keyPair,
           let sig = try? keypair.sign(sigText) {
            query += "&\(QRCODE_GROUP_Sig)=\(sig)"
        }
        query += "&\(QRCODE_GROUP_Version)=\(metadata.version)"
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
