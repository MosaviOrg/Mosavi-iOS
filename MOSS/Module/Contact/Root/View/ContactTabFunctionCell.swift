//
//  ContactTabFunctionCell.swift
//  MOSS
//

import MossClientUI
import UIKit
import SnapKit

class ContactTabFunctionCell: BaseTableViewCell {
    enum Badge {
        /// Hidden
        case none
        /// Red dot with a number
        case number(Int)
        /// Red dot without a number
        case dot
    }

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        normalColor = .bgColorContainer
        highlightedColor = .bgColorContainerActive
        selectionStyle = .none
        setupSubviews()
        buildConstraints()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        badge = .none
    }
    
    var cellType: ContactTabCellType? {
        didSet {
            updateUI()
        }
    }

    var badge: Badge = .none {
        didSet {
            updateUI()
        }
    }

    var badgeText: String? {
        guard case .number(let count) = badge, count > 0 else {
            return nil
        }
        return count > 999 ? "999+" : "\(count)"
    }

    private func updateUI() {
        switch cellType {
        case .newFriends:
            leftIcon.image = .contactNewFriend
            titleLabel.text = "new_friends_title".localized
        case .groupChats:
            leftIcon.image = .contactGroupChat
            titleLabel.text = "contacts_group_chats_title".localized
        case .channelChats:
            leftIcon.image = .contactChannel
            titleLabel.text = "channel_terms_channel_titlecase".localized
        case .tags:
            leftIcon.image = .contactTag
            titleLabel.text = "tags_title".localized
        default:
            break
        }
        separatorLine.snp.remakeConstraints { make in
            make.left.equalTo(cellType == .channelChats ? leftIcon : titleLabel)
            make.bottom.right.equalToSuperview()
            make.height.equalTo(UIDevice.onePixel)
        }
        updateBadge()
    }

    private func updateBadge() {
        switch badge {
        case .none:
            badgeView.isHidden = true
        case .number(let count):
            guard count > 0 else {
                badgeView.isHidden = true
                return
            }
            badgeView.isHidden = false
            badgeLabel.isHidden = false
            badgeLabel.text = badgeText
            badgeLabel.snp.remakeConstraints { make in
                make.center.equalToSuperview()
            }
            badgeView.layer.cornerRadius = 8.0
            if count <= 99 {
                badgeView.snp.remakeConstraints { make in
                    make.width.height.equalTo(16.0)
                    make.centerY.equalTo(leftIcon.snp.top)
                    make.centerX.equalTo(leftIcon.snp.right)
                }
            } else {
                badgeView.snp.remakeConstraints { make in
                    make.height.equalTo(16.0)
                    make.width.equalTo(badgeLabel).inset(-2)
                    make.centerY.equalTo(leftIcon.snp.top)
                    make.centerX.equalTo(leftIcon.snp.right)
                }
            }
        case .dot:
            badgeView.isHidden = false
            badgeLabel.isHidden = true
            badgeView.layer.cornerRadius = 4.0
            badgeView.snp.remakeConstraints { make in
                make.width.height.equalTo(8.0)
                make.centerY.equalTo(leftIcon.snp.top)
                make.centerX.equalTo(leftIcon.snp.right)
            }
        }
    }

    // MARK: UI
    override func setupSubviews() {
        contentView.addSubview(leftIcon)
        contentView.addSubview(titleLabel)
        contentView.addSubview(separatorLine)
        contentView.addSubview(badgeView)
        badgeView.addSubview(badgeLabel)
    }

    override func buildConstraints() {
        leftIcon.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(ContactTabBaseUI.contentLeftOffset)
            make.width.height.equalTo(ContactTabBaseUI.functionIconWH)
            make.centerY.equalToSuperview()
        }
        titleLabel.snp.makeConstraints { make in
            make.centerY.equalTo(leftIcon)
            make.left.equalTo(leftIcon.snp.right).offset(ContactTabBaseUI.contentLeftOffset)
        }
        separatorLine.snp.makeConstraints { make in
            make.left.equalTo(titleLabel)
            make.bottom.right.equalToSuperview()
            make.height.equalTo(UIDevice.onePixel)
        }
    }

    lazy var leftIcon: UIImageView = {
        return UIImageView()
    }()

    lazy var badgeView: UIView = {
        let view = UIView()
        view.backgroundColor = .error6
        view.isHidden = true
        return view
    }()

    lazy var badgeLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .bodyExtraSmall)
        label.textColor = .white100
        return label
    }()

    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleMedium)
        label.textColor = .textColorSecondary
        return label
    }()
}
