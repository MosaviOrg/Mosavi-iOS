//
//  ChatMemberListUserCell.swift
//  MOSS
//

import MossClientUI
import Foundation
import SnapKit
import MossKit

/// Generic user cell for member lists.
///
/// Currently used for group/channel member lists, adding/removing members, Mention, member search, etc.
/// The cell only renders the avatar, name, description, role badge and selection state; name/description/state rules for different scenarios should be resolved in the upper-level model or configuration.
class ChatMemberListUserCell: BaseTableViewCell {
    /// Layout style
    enum LayoutStyle {
        /// Read-only: avatar + name only
        case readonly
        /// Selectable: checkbox + avatar + name
        case selectable
        /// Removable: checkbox + avatar + name + detail button
        case removable
    }

    deinit {
        removeMetadataObserver()
    }

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        normalColor = .bgColorContainer
        highlightedColor = .bgColorContainerActive
        selectionStyle = .none
        addMetadataObserver()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        model = nil
        searchModel = nil
    }

    var model: ChatMemberModel? {
        didSet {
            updateUI()
        }
    }

    var searchModel: SearchUserModel? {
        didSet {
            updateUI()
        }
    }

    var layoutStyle: LayoutStyle = .selectable {
        didSet {
            applyStyle()
        }
    }

    func didSelectedCell() {
        if layoutStyle == .readonly {
            return
        }
        model?.toggleState()
        searchModel?.reverseMultiSelectState()
        updateUI()
    }

    // MARK: - UI

    override func setupSubviews() {
        contentView.addSubview(selectImageView)
        contentView.addSubview(avatarImageView)
        contentView.addSubview(separatorLine)
        contentView.addSubview(labelView)
        contentView.addSubview(detailButton)
        labelView.addSubview(nameView)
        labelView.addSubview(descLabel)
    }

    override func buildConstraints() {
        selectImageView.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(ChatBaseUI.Member.contentLROffset)
            make.width.height.equalTo(ChatBaseUI.Member.userSelectIconWH)
            make.centerY.equalToSuperview()
        }
        avatarImageView.snp.makeConstraints { make in
            make.left.equalTo(selectImageView.snp.right).offset(ChatBaseUI.Member.avatarOffset)
            make.width.height.equalTo(ChatBaseUI.Member.avatarWH)
            make.centerY.equalToSuperview()
        }
        labelView.snp.makeConstraints { make in
            make.left.equalTo(avatarImageView.snp.right).offset(ChatBaseUI.Member.avatarOffset)
            make.right.equalToSuperview().inset(ChatBaseUI.Member.avatarOffset)
            make.centerY.equalTo(avatarImageView)
            make.top.equalTo(nameView)
            make.bottom.equalTo(descLabel)
        }
        detailButton.snp.makeConstraints { make in
            make.width.height.equalTo(24.0)
            make.right.equalToSuperview().inset(ChatBaseUI.Member.contentLROffset * 2.0)
            make.centerY.equalToSuperview()
        }
        nameView.snp.makeConstraints { make in
            make.left.top.right.equalToSuperview()
            make.height.equalTo(20.0)
        }
        descLabel.snp.makeConstraints { make in
            make.top.equalTo(nameView.snp.bottom).offset(2.0)
            make.left.bottom.right.equalToSuperview()
        }
        separatorLine.snp.makeConstraints { make in
            make.left.equalTo(nameView)
            make.bottom.right.equalToSuperview()
            make.height.equalTo(UIDevice.onePixel)
        }

        applyStyle()
    }

    lazy var selectImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = .groupMemberUnselect
        return imageView
    }()

    lazy var avatarImageView: AvatarView = {
        return AvatarView()
    }()

    lazy var labelView: UIView = {
        return UIView()
    }()

    lazy var nameView: ChatMemberNameView = {
        let view = ChatMemberNameView()
        view.font = .pingFangSemibold(ofSize: .bodyLarge)
        view.textColor = .textColorSecondary
        return view
    }()

    lazy var descLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .bodySmall)
        label.textColor = .textColorPrimary
        label.numberOfLines = 1
        return label
    }()

    lazy var detailButton: CustomButton = {
        let button = CustomButton()
        button.image = .groupMemberListDetail
        button.isHidden = true
        button.hitTestEdgeInsets = .init(top: -10, left: -10, bottom: -10, right: -10)
        button.addTarget(self, action: #selector(detailButtonAction), for: .touchUpInside)
        return button
    }()
}
