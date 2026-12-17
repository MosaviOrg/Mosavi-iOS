//
//  QRCodeContainer.swift
//  MOSS
//

import MossClientUI
import MossClientNet
import Foundation
import SnapKit
import MossNostrKit

class QRCodeContainer: BaseView {
    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .bgColorContainer
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    public func updateUI(account: UserAccount) {
        avatarImageView.avatarURL = account.metadata?.pictureURL
        nameLabel.text = account.metadata?.userName
        locationLabel.text = account.metadata?.location
        
        if let npub = account.keyPair?.npub {
            let nostrNpub = Nostr.nostrPrefix + npub
            qrcodeImageView.image = UIImage.QRCodeImage(nostrNpub, scale: 5.0)
        }
    }
    
    // MARK: UI
    override func setupSubviews() {
        addSubview(qrcodeImageView)
        addSubview(avatarImageView)
        addSubview(labelContent)
        labelContent.addSubview(nameLabel)
        labelContent.addSubview(locationLabel)
        addSubview(tipLabel)
    }
    
    override func buildConstraints() {
        qrcodeImageView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.horizontalEdges.equalToSuperview().inset(QRCodeBaseUI.LRPadding)
            make.height.equalTo(qrcodeImageView.snp.width)
        }
        avatarImageView.snp.makeConstraints { make in
            make.width.height.equalTo(QRCodeBaseUI.avatarWH)
            make.left.equalTo(qrcodeImageView).offset(QRCodeBaseUI.avatarPadding)
            make.bottom.equalTo(qrcodeImageView.snp.top).offset(-QRCodeBaseUI.QRCodePadding)
        }
        labelContent.snp.makeConstraints { make in
            make.left.equalTo(avatarImageView.snp.right).offset(QRCodeBaseUI.avatarPadding)
            make.right.equalTo(qrcodeImageView).offset(-QRCodeBaseUI.avatarPadding)
            make.centerY.equalTo(avatarImageView)
        }
        nameLabel.snp.makeConstraints { make in
            make.left.top.equalToSuperview()
            make.right.equalToSuperview()
            make.bottom.equalTo(locationLabel.snp.top)
        }
        locationLabel.snp.makeConstraints { make in
            make.left.bottom.equalToSuperview()
            make.right.equalToSuperview()
        }
        tipLabel.snp.makeConstraints { make in
            make.top.equalTo(qrcodeImageView.snp.bottom).offset(QRCodeBaseUI.QRCodePadding)
            make.centerX.equalToSuperview()
        }
    }
    
    // MARK: Subviews
    lazy var qrcodeImageView: UIImageView = {
        let imageView = UIImageView()
        return imageView
    }()
    lazy var avatarImageView: AvatarView = {
        let imageView = AvatarView()
        imageView.layer.cornerRadius = 8.0
        imageView.layer.masksToBounds = true
        return imageView
    }()
    lazy var labelContent: UIView = {
        return UIView()
    }()
    lazy var nameLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleLarge)
        label.textColor = .textColorSecondary
        label.lineBreakMode = .byTruncatingTail
        return label
    }()
    lazy var locationLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .bodyMedium)
        label.textColor = .textColorSecondary
        label.lineBreakMode = .byTruncatingTail
        return label
    }()
    lazy var tipLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .bodyMedium)
        label.textColor = .textColorPlaceholder
        label.text = "share_qr_code_share_desc".localized
        return label
    }()
}
