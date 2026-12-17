//
//  SearchResultMoreCell.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

class SearchResultMoreCell: BaseTableViewCell {
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        normalColor = .bgColorContainer
        highlightedColor = .bgColorContainerActive
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    var cellType: SearchResultCellType? {
        didSet {
            switch cellType {
            case .contactMore:
                moreLabel.text = "search_section_more_contacts".localized
            case .groupMore:
                moreLabel.text = "search_section_more_group_chat".localized
            case .channelJoinedMore:
                moreLabel.text = "search_section_channel_joined_more_btn".localized
            case .channelUnjoinedMore:
                moreLabel.text = "search_section_channel_not_joined_more_btn".localized
            case .chatMore:
                moreLabel.text = "search_section_more_chat_history".localized
            default:
                moreLabel.text = nil
            }
        }
    }

    override func setupSubviews() {
        contentView.addSubview(moreLabel)
        contentView.addSubview(separatorLine)
    }

    override func buildConstraints() {
        moreLabel.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.left.equalToSuperview().offset(SearchBaseUI.Cell.lrPadding)
        }
        separatorLine.snp.makeConstraints { make in
            make.left.equalTo(moreLabel)
            make.top.right.equalToSuperview()
            make.height.equalTo(UIDevice.onePixel)
        }
    }

    lazy var moreLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .bodySmall)
        label.textColor = .friend3
        return label
    }()
}
