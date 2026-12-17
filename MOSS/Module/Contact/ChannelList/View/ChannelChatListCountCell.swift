//
//  ChannelChatListCountCell.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

class ChannelChatListCountCell: BaseTableViewCell {
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.backgroundColor = .bgColorContainer
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    var count: Int = 0 {
        didSet {
            countLabel.text = "channel_terms_channel_count_text".localizedFormat("\(count)")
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
