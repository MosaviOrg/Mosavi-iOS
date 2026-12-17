//
//  ChatDetailGroupNameCell.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import Foundation
import SnapKit
import MossKit

class ChatDetailNoticeCell: BaseTableViewCell, ChatDetailCellProtocol {

    weak var delegate: ChatDetailCellDelegate?

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        normalColor = .bgColorContainer
        highlightedColor = .bgColorContainerActive
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    var cellType: ChatDetailCellType?

    static func cellHeight(groupEntity: GroupMetadataEntity?) -> CGFloat {
        guard let notice = groupEntity?.notice,
              let groupNotice = GroupNotice.decodeNotice(from: notice),
              groupNotice.content.count > 0 else {
            return ChatDetailBaseUI.Cell.baseHeight
        }
        let noticeContent = groupNotice.content

        let cellWidth = SCREEN_WIDTH
        let noticeLP = ChatDetailBaseUI.Content.LRPadding
        let noticeRP = ChatDetailBaseUI.Content.LRPadding + ChatDetailBaseUI.Content.arrowWH + 8.0
        let noticeWidth = cellWidth - noticeLP - noticeRP

        let font = UIFont.pingFangRegular(ofSize: .titleMedium)
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.minimumLineHeight = ceil(font.lineHeight)
        paragraphStyle.maximumLineHeight = ceil(font.lineHeight)
        let attrs: [NSAttributedString.Key: Any] = [
            .font: font,
            .paragraphStyle: paragraphStyle
        ]
        let attributedText = NSAttributedString(string: noticeContent, attributes: attrs)
        let size: CGSize = .init(width: noticeWidth, height: .greatestFiniteMagnitude)
        let options: NSStringDrawingOptions = [.usesLineFragmentOrigin, .usesFontLeading]
        let textRect = attributedText.boundingRect(with: size, options: options, context: nil)
        let maxTextHeight = min(textRect.height, ceil(font.lineHeight) * 3)
        let cellHeight = maxTextHeight + 40.0 + 10.0

        return cellHeight
    }

    static func cellHeight(channelEntity: ChannelMetadataEntity?) -> CGFloat {
        guard let notice = channelEntity?.notice,
              let groupNotice = GroupNotice.decodeNotice(from: notice),
              groupNotice.content.count > 0 else {
            return ChatDetailBaseUI.Cell.baseHeight
        }
        let noticeContent = groupNotice.content

        let cellWidth = SCREEN_WIDTH
        let noticeLP = ChatDetailBaseUI.Content.LRPadding
        let noticeRP = ChatDetailBaseUI.Content.LRPadding + ChatDetailBaseUI.Content.arrowWH + 8.0
        let noticeWidth = cellWidth - noticeLP - noticeRP

        let font = UIFont.pingFangRegular(ofSize: .titleMedium)
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.minimumLineHeight = ceil(font.lineHeight)
        paragraphStyle.maximumLineHeight = ceil(font.lineHeight)
        let attrs: [NSAttributedString.Key: Any] = [
            .font: font,
            .paragraphStyle: paragraphStyle
        ]
        let attributedText = NSAttributedString(string: noticeContent, attributes: attrs)
        let size: CGSize = .init(width: noticeWidth, height: .greatestFiniteMagnitude)
        let options: NSStringDrawingOptions = [.usesLineFragmentOrigin, .usesFontLeading]
        let textRect = attributedText.boundingRect(with: size, options: options, context: nil)
        let maxTextHeight = min(textRect.height, ceil(font.lineHeight) * 3)
        let cellHeight = maxTextHeight + 40.0 + 10.0

        return cellHeight
    }

    var groupEntity: GroupMetadataEntity?
    func updateGroup(groupEntity: GroupMetadataEntity?) {
        self.groupEntity = groupEntity
        updateUI()
    }

    var channelEntity: ChannelMetadataEntity?
    func updateChannel(channelEntity: ChannelMetadataEntity?) {
        self.channelEntity = channelEntity
        updateUI()
    }

    private func updateUI() {
        titleLabel.text = channelEntity == nil ? "group_detail_group_notice".localized : "channel_profile_announcement_entry_label".localized
        let noticeText = channelEntity?.notice ?? groupEntity?.notice
        if let notice = noticeText,
           let groupNotice = GroupNotice.decodeNotice(from: notice),
           groupNotice.content.count > 0 {
            descLabel.text = groupNotice.content
            descLabel.textAlignment = .left
            descLabel.numberOfLines = 3
            titleLabel.snp.remakeConstraints { make in
                make.left.equalToSuperview().offset(lrPadding)
                make.height.equalTo(24.0)
                make.top.equalToSuperview().offset(8.0)
            }
            descLabel.snp.remakeConstraints { make in
                make.left.equalTo(titleLabel)
                make.right.equalTo(arrowImageView.snp.left).offset(-8.0)
                make.top.equalTo(titleLabel.snp.bottom).offset(8.0)
                make.bottom.equalToSuperview().inset(10.0)
            }
        } else {
            descLabel.text = "group_detail_not_set".localized
            descLabel.textAlignment = .right
            descLabel.numberOfLines = 1
            titleLabel.snp.remakeConstraints { make in
                make.left.equalToSuperview().offset(lrPadding)
                make.centerY.equalToSuperview()
            }
            descLabel.snp.remakeConstraints { make in
                make.right.equalTo(arrowImageView.snp.left).offset(-ChatDetailBaseUI.Content.arrowOffset)
                make.centerY.equalToSuperview()
            }
        }
    }

    override func setupSubviews() {
        contentView.addSubview(titleLabel)
        contentView.addSubview(descLabel)
        contentView.addSubview(arrowImageView)
        contentView.addSubview(separatorLine)
    }

    private let lrPadding = ChatDetailBaseUI.Content.LRPadding
    override func buildConstraints() {
        titleLabel.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(lrPadding)
            make.centerY.equalToSuperview()
        }
        arrowImageView.snp.makeConstraints { make in
            make.right.equalToSuperview().inset(lrPadding)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(ChatDetailBaseUI.Content.arrowWH)
        }
        descLabel.snp.makeConstraints { make in
            make.right.equalTo(arrowImageView.snp.left).offset(-ChatDetailBaseUI.Content.arrowOffset)
            make.centerY.equalToSuperview()
        }
        separatorLine.snp.makeConstraints { make in
            make.left.equalTo(titleLabel)
            make.bottom.right.equalToSuperview()
            make.height.equalTo(UIDevice.onePixel)
        }
    }

    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleMedium)
        label.textColor = .textColorPrimary
        label.numberOfLines = 1
        label.text = "group_detail_group_notice".localized
        return label
    }()

    lazy var descLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .titleMedium)
        label.textColor = .textColorPlaceholder
        label.text = "group_detail_not_set".localized
        label.numberOfLines = 1
        return label
    }()

    lazy var arrowImageView: UIImageView = {
        return UIImageView(image: .rightArrow24)
    }()
}
