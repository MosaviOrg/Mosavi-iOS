//
//  ChatMemberListSearchEmptyCell.swift
//  MOSS
//

import MossClientUI
import Foundation
import SnapKit

class ChatMemberListSearchEmptyCell: BaseTableViewCell {
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.backgroundColor = .bgColorContainer
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func setupSubviews() {
        contentView.addSubview(emptyLabel)
    }

    override func buildConstraints() {
        emptyLabel.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
    }

    lazy var emptyLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleSmall)
        label.textColor = .textColorPlaceholder
        label.text = "search_no_result".localized
        return label
    }()
}
