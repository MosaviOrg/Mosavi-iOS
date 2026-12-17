//
//  GroupChatListCountCell.swift
//  MOSS
//

import MossClientUI
import Foundation
import SnapKit

class GroupChatListCountCell: BaseTableViewCell {
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.backgroundColor = .bgColorContainer
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    var count: Int = 0 {
        didSet {
            countLabel.text = "\(count) \("contacts_counts_group_chats".localized)"
        }
    }

    override func setupSubviews() {
        contentView.addSubview(countLabel)
    }

    override func buildConstraints() {
        countLabel.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
    }

    lazy var countLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleSmall)
        label.textColor = .textColorPlaceholder
        return label
    }()
}
