//
//  MomentsDetailReplyListCell.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit
import YYText

class MomentsDetailReplyListCell: BaseTableViewCell {

    var replyDeleteAction: ((MomentsPostReplyModel?) -> Void)?
    var textTapAction: ((MomentsPostReplyModel?) -> Void)?

    var replyModel: MomentsPostReplyModel? {
        didSet {
            updateUI()
        }
    }

    var isLastCell: Bool = false {
        didSet {
            separatorLine.isHidden = isLastCell
        }
    }

    func updateUI() {
        guard let replyModel else { return }
        avatarView.avatarURL = replyModel.userModel?.avatarURL
        userNameLabel.textColor = .textColorMoments.resolvedAppearanceColor
        userNameLabel.text = replyModel.userModel?.userName
        timeLabel.textColor = .textColorPlaceholder.resolvedAppearanceColor
        timeLabel.text = replyModel.publishedAtText
        contentLabel.attributedText = replyModel.attributedText
    }

    // MARK: - Action

    /// Shows the selected background and menu
    private func showMenu() {
        let topView = Responder.topViewController?.view
        guard let topView else { return }

        var menuItems: [MossMenuItems] = [.copy]
        if replyModel?.isSelf == true {
            menuItems.append(.delete)
        }
        let menuConfig = MossMenuConfiguration(
            menuItems: menuItems,
            action: { [weak self] action in
                self?.menuAction(action)
            },
            superview: topView,
            from: contentLabel,
            rect: contentLabel.bounds,
            activeBackground: .bgColorComponentActive
        )

        MossMenu.showMenu(with: menuConfig)
    }

    private func menuAction(_ action: MossMenuItems) {
        switch action {
        case .copy:
            UIPasteboard.general.string = replyModel?.content
            MSAlert.showCopiedToast()
        case .delete:
            replyDeleteAction?(replyModel)
        }
    }

    // MARK: - Subviews

    override func setupSubviews() {
        contentView.addSubview(avatarView)
        contentView.addSubview(userNameLabel)
        contentView.addSubview(timeLabel)
        contentView.addSubview(contentLabel)
        contentView.addSubview(separatorLine)
    }

    override func buildConstraints() {
        let detailPaddingTB = MomentsPostBaseUI.Reply.detailPaddingTB
        let cellPaddingLR = MomentsPostBaseUI.Reply.cellPaddingLR
        avatarView.snp.makeConstraints { make in
            make.left.equalToSuperview()
            make.top.equalToSuperview().offset(detailPaddingTB + 2)
            make.width.height.equalTo(MomentsPostBaseUI.Reply.avatarSize)
        }
        userNameLabel.snp.makeConstraints { make in
            make.left.equalTo(avatarView.snp.right).offset(MomentsPostBaseUI.Reply.avatarSpacing)
            make.right.equalTo(timeLabel.snp.left).offset(-cellPaddingLR)
            make.top.equalToSuperview().offset(detailPaddingTB)
            make.height.equalTo(MomentsPostBaseUI.Reply.nameHeight)
        }
        timeLabel.snp.makeConstraints { make in
            make.width.equalTo(120)
            make.right.equalToSuperview().inset(cellPaddingLR)
            make.centerY.equalTo(userNameLabel)
        }
        contentLabel.snp.makeConstraints { make in
            make.left.equalTo(userNameLabel)
            make.top.equalTo(userNameLabel.snp.bottom).offset(2)
            make.right.equalToSuperview().inset(cellPaddingLR)
            make.bottom.equalToSuperview().inset(detailPaddingTB)
        }
        separatorLine.snp.makeConstraints { make in
            make.left.equalTo(avatarView)
            make.right.equalTo(timeLabel)
            make.bottom.equalToSuperview()
            make.height.equalTo(UIDevice.onePixel)
        }
    }

    lazy var avatarView: AvatarView = {
        let view = AvatarView()
        let tap = UITapGestureRecognizer.gestureRecognizer { [weak self] _ in
            guard let self else { return }
            guard let authorPubkey = replyModel?.authorPubkey else { return }
            ContactServiceInstance()?.pushContactProfile(with: authorPubkey)
        }
        view.addGestureRecognizer(tap)
        return view
    }()

    lazy var userNameLabel: YYLabel = {
        let label = YYLabel()
        label.font = .pingFangSemibold(ofSize: .bodyMedium)
        label.numberOfLines = 1
        label.textAlignment = .left
        label.lineBreakMode = .byTruncatingTail
        label.isUserInteractionEnabled = true
        label.textTapAction = { [weak self] _, _, _, _ in
            guard let self else { return }
            guard let authorPubkey = replyModel?.authorPubkey else { return }
            ContactServiceInstance()?.pushContactProfile(with: authorPubkey)
        }
        return label
    }()

    lazy var timeLabel: YYLabel = {
        let label = YYLabel()
        label.font = .pingFangRegular(ofSize: .bodySmall)
        label.numberOfLines = 1
        label.textAlignment = .right
        return label
    }()

    lazy var contentLabel: YYLabel = {
        let label = YYLabel()
        label.numberOfLines = 0
        label.lineBreakMode = .byTruncatingTail
        label.textVerticalAlignment = .top
        label.textTapAction = { [weak self] _, _, _, _ in
            guard let self else { return }
            if MossMenu.isShowing == true {
                return
            }
            self.textTapAction?(self.replyModel)
        }
        label.textLongPressAction = { [weak self] _, _, _, _ in
            guard let self else { return }
            showMenu()
        }
        return label
    }()
}
