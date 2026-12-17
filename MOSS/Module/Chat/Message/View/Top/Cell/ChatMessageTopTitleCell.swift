//
//  ChatMessageTopTitleCell.swift
//  MOSS
//

import MossClientUI
import Foundation
import SnapKit

class ChatMessageTopTitleCell: BaseTableViewCell {

    var cellType: ChatMessageTopCellType? {
        didSet {
            updateUI()
        }
    }

    var requestCount: Int = 0 {
        didSet {
            if cellType == .request {
                titleLabel.text = "\("message_tag_alarm_join_request".localized) (\(requestCount))"
            }
        }
    }

    var notice: String? {
        didSet {
            switch cellType {
            case .notification:
                var text = "message_tag_alarm_group_notice".localized
                if let notice, notice.count > 0 {
                    text += (": " + notice)
                }
                titleLabel.text = text
            case .channelNotification:
                var text = "channel_profile_announcement_entry_label".localized
                if let notice, notice.count > 0 {
                    text += (": " + notice)
                }
                titleLabel.text = text
            default:
                break
            }
        }
    }

    private func updateUI() {
        iconImageView.image = cellType?.cellIcon
        titleLabel.text = cellType?.cellTitle
    }

    override func setupSubviews() {
        contentView.addSubview(containerView)
        containerView.addSubview(iconImageView)
        containerView.addSubview(titleLabel)
        containerView.addSubview(arrowImageView)
    }

    override func buildConstraints() {
        containerView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(4.0)
            make.bottom.centerX.equalToSuperview()
            make.horizontalEdges.equalToSuperview().inset(ChatMessageTopBaseUI.containerLRPadding)
        }
        iconImageView.snp.makeConstraints { make in
            make.width.height.equalTo(ChatMessageTopBaseUI.iconWH)
            make.left.equalToSuperview().offset(ChatMessageTopBaseUI.iconLRPadding)
            make.centerY.equalToSuperview()
        }
        titleLabel.snp.makeConstraints { make in
            make.left.equalTo(iconImageView.snp.right).offset(ChatMessageTopBaseUI.iconOffset)
            make.centerY.equalTo(iconImageView)
            make.right.equalTo(arrowImageView.snp.left).offset(-ChatMessageTopBaseUI.iconOffset)
        }
        arrowImageView.snp.makeConstraints { make in
            make.width.height.equalTo(ChatMessageTopBaseUI.iconWH)
            make.right.equalToSuperview().inset(ChatMessageTopBaseUI.iconLRPadding)
            make.centerY.equalTo(iconImageView)
        }
    }

    lazy var containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .bgColorContainer
        view.layer.cornerRadius = 6.0
        view.layer.masksToBounds = true
        return view
    }()

    lazy var iconImageView: UIImageView = {
        return UIImageView()
    }()

    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleSmall)
        label.textColor = .textColorCardtext
        label.numberOfLines = 1
        return label
    }()

    lazy var arrowImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = .rightArrow24
        return imageView
    }()
}
