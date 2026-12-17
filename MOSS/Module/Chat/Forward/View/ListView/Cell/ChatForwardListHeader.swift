//
//  ChatForwardListHeader.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

/// Header above the chat list, showing "Recent Chat"
class ChatForwardListHeader: BaseTableViewCell {
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        normalColor = .bgColorSecondarycontainer
        selectionStyle = .none
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func setupSubviews() {
        contentView.addSubview(titleLabel)
    }

    override func buildConstraints() {
        titleLabel.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(16.0)
            make.centerY.equalToSuperview()
        }
    }

    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.text = "se_select_chats_recent_chats_title".localized
        label.font = .pingFangSemibold(ofSize: .titleSmall)
        label.textColor = .textColorPlaceholder
        return label
    }()
}
