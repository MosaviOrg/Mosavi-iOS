//
//  ContactAddPubkeyCell.swift
//  MOSS
//

import MossClientUI
import UIKit
import SnapKit
import MossKit

class ContactAddPubkeyCell: BaseTableViewCell {

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.backgroundColor = .bgColorPage
        setupPubkey()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupPubkey() {
        guard let keyPair = AccountServiceInstance()?.keyPair else {
            return
        }
        pubkeyLabel.text = keyPair.npub
    }
    
    // MARK: Action
    @objc private func copyButtonAction() {
        guard let keyPair = AccountServiceInstance()?.keyPair else {
            return
        }
        Self.cancelPreviousPerformRequests(withTarget: self)
        UIPasteboard.general.string = keyPair.npub
        MSAlert.showCopiedToast()
        copyButton.image = .contactPubkeyCopied
        self.perform(#selector(revertCopyButton), with: nil, afterDelay: 2.5)
    }

    @objc private func revertCopyButton() {
        copyButton.image = .contactPubkeyCopy
    }
    
    @objc private func qrcodeButtonAction() {
        QRCodeServiceInstance()?.showLoginUserQRCode()
    }
    
    // MARK: UI
    override func setupSubviews() {
        contentView.addSubview(containerView)
        containerView.addSubview(titleLabel)
        containerView.addSubview(pubkeyLabel)
        containerView.addSubview(copyButton)
        containerView.addSubview(qrcodeButton)
    }
    
    override func buildConstraints() {
        containerView.snp.makeConstraints { make in
            make.horizontalEdges.equalToSuperview()
            make.verticalEdges.equalToSuperview().inset(ContactAddBaseUI.pubkeyTBOffset)
        }
        qrcodeButton.snp.makeConstraints { make in
            make.width.height.equalTo(ContactAddBaseUI.pubkeyButtonWH)
            make.centerY.equalToSuperview()
            make.right.equalToSuperview().inset(12)
        }
        copyButton.snp.makeConstraints { make in
            make.width.height.equalTo(ContactAddBaseUI.pubkeyButtonWH)
            make.centerY.equalToSuperview()
            make.right.equalTo(qrcodeButton.snp.left).offset(-4)
        }
        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(10)
            make.left.equalToSuperview().offset(ContactAddBaseUI.pubkeyLROffset)
            make.right.equalTo(copyButton.snp.left).offset(-12)
            make.height.equalTo(18)
        }
        pubkeyLabel.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(2)
            make.left.right.equalTo(titleLabel)
            make.height.equalTo(22)
        }
    }
    
    lazy var containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .bgColorContainer
        return view
    }()
    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.text = "contact_tab_my_pubkey".localized
        label.textColor = .textColorPrimary
        label.font = .pingFangRegular(ofSize: .bodySmall)
        return label
    }()
    lazy var pubkeyLabel: UILabel = {
        let label = UILabel()
        label.textColor = .textColorPrimary
        label.font = .pingFangMedium(ofSize: .bodyLarge)
        label.numberOfLines = 1
        label.lineBreakMode = .byTruncatingMiddle
        return label
    }()
    lazy var copyButton: CustomButton = {
        let button = CustomButton()
        button.image = .contactPubkeyCopy
        button.addTarget(self, action: #selector(copyButtonAction), for: .touchUpInside)
        return button
    }()
    lazy var qrcodeButton: CustomButton = {
        let button = CustomButton()
        button.image = .contactPubkeyQrcode
        button.addTarget(self, action: #selector(qrcodeButtonAction), for: .touchUpInside)
        return button
    }()
}
