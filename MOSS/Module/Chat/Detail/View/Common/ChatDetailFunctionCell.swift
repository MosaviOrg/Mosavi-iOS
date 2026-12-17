//
//  ChatDetailFunctionCell.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import SnapKit
import UIKit

class ChatDetailFunctionCell: BaseTableViewCell, ChatDetailCellProtocol {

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
            updateUI()
        }
    }

    private func updateUI() {
        titleLabel.text = cellType?.functionTitle
        rightIcon.image = cellType?.functionIcon
        rightIcon.isHidden = rightIcon.image == nil
        updateRightLabel()
        updateTitleConstraints()
    }

    func updateTitleConstraints() {
        let leftOffset = cellType?.isSubCell == true ? lrPadding + 20 : lrPadding
        titleLabel.snp.remakeConstraints { make in
            make.centerY.equalToSuperview()
            make.left.equalToSuperview().offset(leftOffset)
            if rightIcon.isHidden == false {
                make.right.lessThanOrEqualTo(rightIcon.snp.left).offset(-ChatDetailBaseUI.Content.arrowOffset)
            } else if rightLabel.isHidden == false {
                make.right.lessThanOrEqualTo(rightLabel.snp.left).offset(-ChatDetailBaseUI.Content.arrowOffset)
            } else {
                make.right.lessThanOrEqualTo(arrowImageView.snp.left).offset(-ChatDetailBaseUI.Content.arrowOffset)
            }
        }
    }

    func updateRightLabel() {
        rightLabel.textColor = .textColorPlaceholder
        rightLabel.text = nil
        rightLabel.isHidden = true
        switch cellType {
        case .groupInfo:
            rightLabel.text = groupEntity?.name
            rightLabel.isHidden = false
        case .channelInfo:
            rightLabel.text = channelEntity?.name
            rightLabel.isHidden = false
        case .channelMember:
            if let memberCount = channelEntity?.memberCount {
                let countText = NumberFormatter.localizedString(
                    from: NSNumber(value: memberCount),
                    number: .decimal
                )
                rightLabel.text = String(format: "channel_member_count_titlecase".localized, countText)
                rightLabel.isHidden = false
            }
        case .groupRemark:
            rightLabel.text = groupEntity?.remark
            rightLabel.isHidden = false
        case .channelRemark:
            rightLabel.text = channelEntity?.remark
            rightLabel.isHidden = false
        case .channelMyAlias:
            if let alias = selfChannelMemberEntity?.alias, alias.count > 0 {
                rightLabel.text = alias
            } else {
                rightLabel.text = AccountServiceInstance()?.userAccount?.metadata?.userName
            }
            rightLabel.isHidden = false
        case .groupMyAlias:
            if let alias = selfMemberEntity?.alias, alias.count > 0 {
                rightLabel.text = alias
            } else {
                rightLabel.text = AccountServiceInstance()?.userAccount?.metadata?.userName
            }
            rightLabel.isHidden = false
        case .channelManage:
            rightLabel.text = nil
            rightLabel.isHidden = true
        case .burnAfterReadTTLSubCell:
            let ttl = chatEntity?.metadata?.barTTL ?? 0
            if ttl > 0 {
                rightLabel.text = TimeUnitLocalized.localizedDurationString(ttl)
                rightLabel.isHidden = false
            }
        case .groupChangeOwner:
            if let groupId = groupEntity?.id,
               let info = groupService?.dbCoordinator.changeOwnerData[groupId], info.isExpired == false {
                rightLabel.textColor = .textColorMoments
                rightLabel.text = "group_transfer_ownership_menu_status_awaiting_recipient_confirmation".localized
                rightLabel.isHidden = false
            }
        case .channelTransfer:
            if let channelId = channelEntity?.id,
               let info = channelService?.dbCoordinator.ownerTransferData[channelId], info.isExpired == false {
                rightLabel.textColor = .textColorMoments
                rightLabel.text = "group_transfer_ownership_menu_status_awaiting_recipient_confirmation".localized
                rightLabel.isHidden = false
            }
        default:
            break
        }
    }

    func hideSeparatorLine(isHidden: Bool) {
        separatorLine.isHidden = isHidden
    }

    var chatEntity: ChatEntity?
    func updateChat(chatEntity: ChatEntity?) {
        self.chatEntity = chatEntity
        updateUI()
    }

    var groupEntity: GroupMetadataEntity?
    func updateGroup(groupEntity: GroupMetadataEntity?) {
        self.groupEntity = groupEntity
        updateUI()
    }

    var selfMemberEntity: GroupMemberEntity?
    func updateSelfMember(memberEntity: GroupMemberEntity?) {
        self.selfMemberEntity = memberEntity
        updateUI()
    }

    var channelEntity: ChannelMetadataEntity?
    func updateChannel(channelEntity: ChannelMetadataEntity?) {
        self.channelEntity = channelEntity
        updateUI()
    }

    var selfChannelMemberEntity: ChannelMemberEntity?
    func updateSelfChannelMember(memberEntity: ChannelMemberEntity?) {
        self.selfChannelMemberEntity = memberEntity
        updateUI()
    }

    // MARK: - UI

    override func setupSubviews() {
        contentView.addSubview(titleLabel)
        contentView.addSubview(rightLabel)
        contentView.addSubview(rightIcon)
        contentView.addSubview(arrowImageView)
        contentView.addSubview(separatorLine)
    }

    private let lrPadding = ChatDetailBaseUI.Content.LRPadding
    override func buildConstraints() {
        titleLabel.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.left.equalToSuperview().offset(lrPadding)
            make.right.lessThanOrEqualTo(arrowImageView.snp.left).offset(-ChatDetailBaseUI.Content.arrowOffset)
        }
        arrowImageView.snp.makeConstraints { make in
            make.width.height.equalTo(ChatDetailBaseUI.Content.arrowWH)
            make.centerY.equalToSuperview()
            make.right.equalToSuperview().inset(lrPadding)
        }
        rightLabel.snp.makeConstraints { make in
            make.right.equalTo(arrowImageView.snp.left).offset(-ChatDetailBaseUI.Content.arrowOffset)
            make.centerY.equalToSuperview()
            make.width.lessThanOrEqualTo(144.0)
        }
        rightIcon.snp.makeConstraints { make in
            make.width.height.equalTo(ChatDetailBaseUI.Content.iconWH)
            make.right.equalTo(arrowImageView.snp.left).offset(-ChatDetailBaseUI.Content.arrowOffset)
            make.centerY.equalToSuperview()
        }
        separatorLine.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(lrPadding)
            make.bottom.right.equalToSuperview()
            make.height.equalTo(UIDevice.onePixel)
        }
    }

    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleMedium)
        label.textColor = .textColorPrimary
        label.numberOfLines = 1
        label.lineBreakMode = .byTruncatingTail
        label.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        return label
    }()

    lazy var rightLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .titleMedium)
        label.textColor = .textColorPlaceholder
        label.numberOfLines = 1
        label.textAlignment = .right
        label.isHidden = true
        label.lineBreakMode = .byTruncatingTail
        label.setContentCompressionResistancePriority(.defaultHigh, for: .horizontal)
        label.setContentHuggingPriority(.defaultHigh, for: .horizontal)
        return label
    }()

    lazy var rightIcon: UIImageView = {
        let imageView = UIImageView()
        imageView.isHidden = true
        return imageView
    }()

    lazy var arrowImageView: UIImageView = {
        return UIImageView(image: .rightArrow24)
    }()
}
