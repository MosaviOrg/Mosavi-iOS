//
//  ChatDetailSwitchCell.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import MossKit
import SnapKit

extension ChatDetailCellType {
    var switchTitle: String? {
        switch self {
        case .mute:
            return "chat_details_mute".localized
        case .sticky:
            return "chat_details_top".localized
        case .groupSaveToContacts:
            return "group_detail_save_to_contact".localized
        case .channelSaveToContacts:
            return "group_detail_save_to_contact".localized
        case .groupOnScreenNames:
            return "group_detail_on_screen_name".localized
        case .channelOnScreenNames:
            return "channel_profile_show_member_nickname_switch_label".localized
        case .channelPublicSearch:
            return "channel_profile_manage_public_search_switch_label".localized
        case .channelAllMute:
            return "channel_profile_manage_mute_all_members_switch_label".localized
        case .groupAllowShare, .groupRequiresReview:
            return "group_manage_group_allow_sharing".localized
        case .burnAfterReadTTL:
            return "chat_disappear_msg_generic_name".localized
        default:
            return nil
        }
    }

    var switchDesc: String? {
        switch self {
        case .groupAllowShare, .groupRequiresReview:
            return "group_manage_sharing_desc".localized
        case .channelPublicSearch:
            return "channel_profile_manage_public_search_switch_desc".localized
        default:
            return nil
        }
    }
}

class ChatDetailSwitchCell: BaseTableViewCell, ChatDetailCellProtocol {

    weak var delegate: ChatDetailCellDelegate?

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.backgroundColor = .bgColorContainer
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    var cellType: ChatDetailCellType? {
        didSet {
            updateUI()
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

    var channelEntity: ChannelMetadataEntity?
    func updateChannel(channelEntity: ChannelMetadataEntity?) {
        self.channelEntity = channelEntity
        updateUI()
    }

    private func updateUI() {
        titleLabel.text = cellType?.switchTitle
        let desc = cellType?.switchDesc
        descLabel.text = desc
        descLabel.isHidden = desc?.isEmpty != false
        updateSwitch()
    }

    private func updateSwitch() {
        switch cellType {
        case .mute:
            cellSwitch.isOn = chatEntity?.isMute ?? false
        case .sticky:
            cellSwitch.isOn = chatEntity?.isSticky ?? false
        case .groupRequiresReview:
            cellSwitch.isOn = groupEntity?.requireReview == true
        case .groupSaveToContacts:
            cellSwitch.isOn = groupEntity?.saveToContacts ?? false
        case .channelSaveToContacts:
            cellSwitch.isOn = channelEntity?.saveToContacts ?? false
        case .groupOnScreenNames:
            cellSwitch.isOn = groupEntity?.onScreenNames ?? false
        case .channelOnScreenNames:
            cellSwitch.isOn = channelEntity?.onScreenNames ?? false
        case .channelPublicSearch:
            cellSwitch.isOn = channelEntity?.publicSearchEnabled ?? false
        case .channelAllMute:
            cellSwitch.isOn = channelEntity?.allMuted ?? false
        case .burnAfterReadTTL:
            let ttl = chatEntity?.metadata?.barTTL ?? 0
            cellSwitch.isOn = ttl > 0
        default:
            cellSwitch.isOn = false
        }
    }

    // MARK: Action
    @objc private func switchAction(_ sender: UISwitch) {
        guard let cellType else {
            return
        }
        switch cellType {
        case .mute:
            delegate?.didChangeMute(enabled: sender.isOn)
        case .sticky:
            delegate?.didChangeSticky(enabled: sender.isOn)
        case .groupAllowShare:
            delegate?.groupAllowShareAction(enable: sender.isOn)
        case .groupRequiresReview:
            delegate?.groupRequiresReviewAction(enable: sender.isOn)
        case .groupSaveToContacts:
            delegate?.didChangeSaveToContacts(enabled: sender.isOn)
        case .channelSaveToContacts:
            delegate?.didChangeSaveToContacts(enabled: sender.isOn)
        case .groupOnScreenNames:
            delegate?.didChangeOnScreenNames(enabled: sender.isOn)
        case .channelOnScreenNames:
            delegate?.didChangeOnScreenNames(enabled: sender.isOn)
        case .channelPublicSearch:
            delegate?.didChangeChannelPublicSearch(enabled: sender.isOn)
        case .channelAllMute:
            delegate?.didChangeChannelAllMute(enabled: sender.isOn)
        case .burnAfterReadTTL:
            delegate?.burnAfterReadTTLAction(enable: sender.isOn)
        default:
            break
        }
    }

    // MARK: UI
    override func setupSubviews() {
        contentView.addSubview(labelView)
        labelView.addSubview(labelStackView)
        contentView.addSubview(cellSwitch)
        contentView.addSubview(separatorLine)
    }

    override func buildConstraints() {
        let lrPadding = ChatDetailBaseUI.Content.LRPadding
        labelView.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(lrPadding)
            make.right.equalTo(cellSwitch.snp.left).offset(-lrPadding)
            make.centerY.equalToSuperview()
        }
        labelStackView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        cellSwitch.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.right.equalToSuperview().inset(lrPadding)
        }
        separatorLine.snp.makeConstraints { make in
            make.left.equalTo(titleLabel)
            make.bottom.right.equalToSuperview()
            make.height.equalTo(UIDevice.onePixel)
        }
    }

    lazy var labelView: UIView = {
        return UIView()
    }()

    lazy var labelStackView: UIStackView = {
        let stackView = UIStackView(arrangedSubviews: [titleLabel, descLabel])
        stackView.axis = .vertical
        stackView.alignment = .fill
        stackView.spacing = 8.0
        return stackView
    }()

    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleMedium)
        label.textColor = .textColorPrimary
        label.numberOfLines = 1
        label.lineBreakMode = .byTruncatingTail
        label.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        return label
    }()

    lazy var descLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .bodyMedium)
        label.textColor = .textColorPlaceholder
        label.numberOfLines = 2
        label.lineBreakMode = .byTruncatingTail
        label.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        return label
    }()

    lazy var cellSwitch: UISwitch = {
        let cellSwitch = UISwitch()
        cellSwitch.setContentCompressionResistancePriority(.required, for: .horizontal)
        cellSwitch.setContentHuggingPriority(.required, for: .horizontal)
        cellSwitch.addTarget(self, action: #selector(switchAction(_:)), for: .valueChanged)
        return cellSwitch
    }()
}
