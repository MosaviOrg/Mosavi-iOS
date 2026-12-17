//
//  ContactProfilePubkeyCell.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import MossKit
import SnapKit
import MossNostrKit

class ContactProfilePubkeyCell: BaseTableViewCell, ContactProfileCellProtocol {

    var cellType: ContactProfileCellType? = .pubkey

    func updateUI(with userEntity: UserMetadataEntity) {
        let publicKey = PublicKey(hex: userEntity.pubkey)
        pubkeyView.publicKey = publicKey
    }
    
    // MARK: UI
    override func setupSubviews() {
        contentView.backgroundColor = .bgColorContainer
        contentView.addSubview(titleLabel)
        contentView.addSubview(pubkeyView)
    }
    
    override func buildConstraints() {
        titleLabel.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(ContactProfileBaseUI.contentLROffset)
            make.centerY.equalToSuperview()
            make.width.equalTo(ContactProfileBaseUI.leftContentWidth)
        }
        pubkeyView.snp.makeConstraints { make in
            make.left.equalTo(titleLabel.snp.right).offset(ContactProfileBaseUI.leftContentPaddingR)
            make.right.equalToSuperview().inset(ContactProfileBaseUI.contentLROffset)
            make.height.equalTo(ContactProfileBaseUI.copyIconWH)
            make.centerY.equalToSuperview()
        }
    }
    
    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleMedium)
        label.textColor = .textColorSecondary
        label.text = "me_tab_my_pubkey".localized
        label.adjustsFontSizeToFitWidth = true
        label.setContentCompressionResistancePriority(.required, for: .horizontal)
        return label
    }()

    lazy var pubkeyView: KeyPairCopyView = {
        return KeyPairCopyView(publicKey: nil)
    }()
}
