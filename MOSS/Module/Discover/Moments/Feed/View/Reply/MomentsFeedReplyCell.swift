//
//  MomentsFeedReplyCell.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit
import YYText

class MomentsFeedReplyCell: BaseTableViewCell {

    private(set) var model: MomentsPostReplyModel?

    var replyDeleteAction: (() -> Void)?
    var replyTextTapAction: (() -> Void)?

    func updateUI(with model: MomentsPostReplyModel) {
        self.model = model
        if contentLabel.attributedText != model.attributedText {
            contentLabel.attributedText = model.attributedText
            if model.isOverflow {
                contentLabel.truncationToken = model.createTruncationToken { [weak self] in
                    guard let self else { return }
                    self.expandReply()
                }
            } else {
                contentLabel.truncationToken = nil
            }
        }
    }

    // MARK: - Action

    private func expandReply() {
        guard let model else { return }
        guard let nav = self.navigationController() else { return }

        var attrText = model.attributedText
        if let startIndex = model.attributedContentStartIndex {
            let length = attrText.length - startIndex
            let range = NSRange(location: startIndex, length: length)
            attrText = attrText.attributedSubstring(from: range)
        }
        let textPreviewVC = MomentsReplyTextPreviewViewController(attrText: attrText)
        if let userName = model.userModel?.userName {
            textPreviewVC.title = String(format: "moments_feed_post_comment_page_title".localized, String(userName))
        }
        nav.pushViewController(textPreviewVC, animated: true)
    }

    /// Shows the selected background and menu
    private func showMenu() {
        let topView = Responder.topViewController?.view
        guard let topView else { return }

        var menuItems: [MossMenuItems] = [.copy]
        if model?.isSelf == true {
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
            UIPasteboard.general.string = model?.content
            MSAlert.showCopiedToast()
        case .delete:
            replyDeleteAction?()
        }
    }

    // MARK: - Subviews

    override func setupSubviews() {
        super.setupSubviews()
        contentView.addSubview(contentLabel)
    }

    override func buildConstraints() {
        super.buildConstraints()
        contentLabel.snp.makeConstraints { make in
            make.top.equalToSuperview()
            make.bottom.equalToSuperview().inset(MomentsPostBaseUI.Reply.feedPaddingTB)
            make.left.right.equalToSuperview().inset(MomentsPostBaseUI.Reply.cellPaddingLR)
        }
    }

    lazy var contentLabel: YYLabel = {
        let label = YYLabel()
        label.numberOfLines = UInt(AppSettings.Moments.maxNumberOfReplyLine)
        label.lineBreakMode = .byTruncatingTail
        label.textVerticalAlignment = .top
        label.displaysAsynchronously = false
        label.textTapAction = { [weak self] _, _, _, _ in
            guard let self else { return }
            if MossMenu.isShowing == true {
                return
            }
            self.replyTextTapAction?()
        }
        label.textLongPressAction = { [weak self] _, _, _, _ in
            guard let self else { return }
            showMenu()
        }
        return label
    }()
}
