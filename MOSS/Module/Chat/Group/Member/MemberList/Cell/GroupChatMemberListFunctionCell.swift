//
//  GroupChatMemberListFunctionCell.swift
//  MOSS
//

import MossClientUI
import Foundation
import SnapKit

class GroupChatMemberListFunctionCell: BaseCollectionViewCell {

    var cellType: GroupChatMemberListCellType = .add {
        didSet {
            updateUI()
        }
    }

    private func updateUI() {
        switch cellType {
        case .add:
            avatarView.image = .groupMemberAdd
        case .remove:
            avatarView.image = .groupMemberRemove
        case .share:
            avatarView.image = .groupMemberShare
        default:
            avatarView.image = nil
        }
    }

    override func setupSubviews() {
        contentView.addSubview(avatarView)
    }

    override func buildConstraints() {
        avatarView.snp.makeConstraints { make in
            make.width.height.equalTo(ChatBaseUI.Detail.avatarWH)
            make.top.centerX.equalToSuperview()
        }
    }

    lazy var avatarView: UIImageView = {
        let imageView = UIImageView()
        return imageView
    }()
}
