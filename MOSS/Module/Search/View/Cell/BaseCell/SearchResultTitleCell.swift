//
//  SearchResultTitleCell.swift
//  MOSS
//

import MossClientUI
import Foundation
import SnapKit

class SearchResultTitleCell: BaseTableViewCell {
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.backgroundColor = .bgColorContainer
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    var cellType: SearchResultCellType? {
        didSet {
            switch cellType {
            case .contactTitle:
                titleLabel.text = "search_section_name_contacts".localized
            case .groupTitle:
                titleLabel.text = "search_section_name_group_chat".localized
            case .channelJoinedTitle:
                titleLabel.text = "search_section_channel_joined_title".localized
            case .channelUnjoinedTitle:
                titleLabel.text = "search_section_channel_not_joined_title".localized
            case .chatTitle:
                titleLabel.text = "search_section_name_chat_history".localized
            case .messageTitle:
                titleLabel.text = "search_section_name_related_chats".localized
            default:
                titleLabel.text = nil
            }
        }
    }

    override func setupSubviews() {
        contentView.addSubview(titleLabel)
        contentView.addSubview(separatorLine)
    }

    override func buildConstraints() {
        titleLabel.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.left.equalToSuperview().offset(SearchBaseUI.Cell.lrPadding)
        }
        separatorLine.snp.makeConstraints { make in
            make.left.equalTo(titleLabel)
            make.bottom.right.equalToSuperview()
            make.height.equalTo(UIDevice.onePixel)
        }
    }

    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleSmall)
        label.textColor = .textColorPlaceholder
        return label
    }()
}
