//
//  ChatDetailGroupLeaveCell.swift
//  MOSS
//

import MossClientUI
import Foundation
import SnapKit

class ChatDetailGroupLeaveCell: BaseTableViewCell, ChatDetailCellProtocol {

    weak var delegate: ChatDetailCellDelegate?

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        normalColor = .bgColorContainer
        highlightedColor = .bgColorContainerActive
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    var cellType: ChatDetailCellType? {
        didSet {
            switch cellType {
            case .groupLeave:
                titleLabel.text = "group_detail_leave".localized
            case .groupDisband:
                titleLabel.text = "group_manage_disband".localized
            case .groupDelete:
                titleLabel.text = "group_detail_delete_chat".localized
            case .channelLeave:
                titleLabel.text = "channel_profile_leave_channel_label".localized
            case .channelDisband:
                titleLabel.text = "channel_profile_manage_dissolve_channel_btn".localized
            case .channelDelete:
                titleLabel.text = "channel_profile_delete_channel_btn".localized
            default:
                break
            }
        }
    }

    override func setupSubviews() {
        contentView.addSubview(titleLabel)
    }

    override func buildConstraints() {
        titleLabel.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
    }

    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleMedium)
        label.textColor = .error6
        label.text = "group_detail_leave".localized
        label.numberOfLines = 1
        return label
    }()
}
