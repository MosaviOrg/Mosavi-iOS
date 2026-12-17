//
//  GroupChatListMultiGroupCell.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import MossKit
import SnapKit

class GroupChatListMultiGroupCell: GroupChatListGroupCell {

    func didSelectedCell() {
        groupEntity?.reverseMultiSelectState()
        updateUI()
    }

    override var isLastUser: Bool {
        didSet {
            separatorLine.snp.remakeConstraints { make in
                make.left.equalTo(isLastUser ? selectImageView : nameLabel)
                make.bottom.right.equalToSuperview()
                make.height.equalTo(UIDevice.onePixel)
            }
        }
    }

    override func updateUI() {
        super.updateUI()
        if let groupEntity {
            updateState(groupEntity: groupEntity)
        }
    }

    private func updateState(groupEntity: GroupMetadataEntity) {
        switch groupEntity.multiSelectState {
        case .disable:
            selectImageView.image = .groupMemberUnselect
            contentView.alpha = SettingsServiceInstance.isDarkInterfaceStyle ? 0.5 : 0.3
        case .unselect:
            selectImageView.image = .groupMemberUnselect
            contentView.alpha = 1.0
        case .select:
            selectImageView.image = .groupMemberSelect
            contentView.alpha = 1.0
        }
    }

    // MARK: - UI

    override func setupSubviews() {
        super.setupSubviews()
        contentView.addSubview(selectImageView)
    }

    override func buildConstraints() {
        super.buildConstraints()
        selectImageView.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(ContactTabBaseUI.contentLeftOffset)
            make.width.height.equalTo(20)
            make.centerY.equalToSuperview()
        }
        avatarImageView.snp.remakeConstraints { make in
            make.left.equalTo(selectImageView.snp.right).offset(ContactTabBaseUI.contentLeftOffset)
            make.width.height.equalTo(ContactTabBaseUI.userAvatarWH)
            make.centerY.equalToSuperview()
        }
    }

    lazy var selectImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = .groupMemberUnselect
        return imageView
    }()

}
