//
//  MomentsContentTextView.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit
import UIKit
import YYText

class MomentsContentTextView: BaseView, MomentsPostContentViewProtocol {
    var maxNumberOfLines: UInt {
        return UInt(AppSettings.Moments.maxNumberOfLines)
    }

    var contentModel: MomentsPostContentModel?

    var textTapAction: (() -> Void)?
    var overflowAction: (() -> Void)?

    // MARK: - Public Methods
    func updateUI(with postModel: MomentsPostModel) {
        let contentModel = postModel.contentModel
        updateTextLabel(with: contentModel)
        updateButton(with: contentModel)
        self.contentModel = contentModel
    }

    // MARK: - Private Methods
    /// Shows the selected background and menu
    private func showMenu() {
        let topView = Responder.topViewController?.view
        guard let topView else { return }
        // Position where the menu is shown
        let targetRect = textLabel.bounds

        let menuConfig = MossMenuConfiguration(
            menuItems: [.copy],
            action: { [weak self] action in
                self?.menuAction(action)
            },
            superview: topView,
            from: textLabel,
            rect: targetRect,
            activeBackground: .bgColorComponentActive
        )

        MossMenu.showMenu(with: menuConfig)
    }

    private func menuAction(_ action: MossMenuItems) {
        switch action {
        case .copy:
            UIPasteboard.general.string = contentModel?.content
            MSAlert.showCopiedToast()
        default:
            break
        }
    }

    private func updateTextLabel(with model: MomentsPostContentModel) {
        if textLabel.attributedText != model.attributedText {
            textLabel.attributedText = model.attributedText
        }
        updateTextNumberOfLines(with: model)
        updateConstraints(with: model.layout.textLayout)
    }

    private func updateTextNumberOfLines(with model: MomentsPostContentModel) {
        if model.layout.textLayout.overflowState == .collapsed {
            // If collapsed, set the maximum number of lines
            textLabel.numberOfLines = maxNumberOfLines
        } else {
            textLabel.numberOfLines = 0  // No limit
        }
    }

    private func updateConstraints(with layout: MomentsPostTextLayoutModel) {
        textLabel.snp.updateConstraints { make in
            make.height.equalTo(layout.textViewRenderHeight)
        }
    }

    private func updateButton(with model: MomentsPostContentModel) {
        let overflowState = model.layout.textLayout.overflowState
        switch overflowState {
        case .none, .ignore:
            overflowButton.isHidden = true
        case .expanded:
            overflowButton.text = "moments_feed_post_text_collapse_btn".localized
            overflowButton.isHidden = false
        case .collapsed:
            overflowButton.text = "moments_feed_post_text_expand_btn".localized
            overflowButton.isHidden = false
        }
    }

    // MARK: - Subviews
    override func setupSubviews() {
        addSubview(textLabel)
        addSubview(overflowButton)
    }

    override func buildConstraints() {
        textLabel.snp.makeConstraints { make in
            make.top.left.right.equalToSuperview()
            make.height.equalTo(0)
        }
        // The button is pinned to the bottom left
        overflowButton.snp.makeConstraints { make in
            make.top.equalTo(textLabel.snp.bottom).offset(MomentsPostBaseUI.commonPadding)
            make.left.equalToSuperview()
        }
    }

    lazy var textLabel: YYLabel = {
        let label = YYLabel()
        label.numberOfLines = maxNumberOfLines
        label.lineBreakMode = .byTruncatingTail
        label.textColor = .textColorSecondary
        label.textVerticalAlignment = .top
        // Fixes flicker when the text is re-rendered
        label.displaysAsynchronously = false
        label.textTapAction = { [weak self] _, _, _, _ in
            guard let self else { return }
            if MossMenu.isShowing == true {
                return
            }
            self.textTapAction?()
        }
        label.textLongPressAction = { [weak self] _, _, _, _ in
            guard let self else { return }
            showMenu()
        }

        return label
    }()

    lazy var overflowButton: UILabel = {
        let label = UILabel()
        label.text = "moments_feed_post_text_expand_btn".localized
        label.isHidden = true
        label.textColor = .textColorMoments
        label.font = MomentsPostBaseUI.Content.font
        label.textAlignment = .left

        let tap = UITapGestureRecognizer.gestureRecognizer { [weak self] _ in
            self?.overflowAction?()
        }
        label.addGestureRecognizer(tap)
        label.isUserInteractionEnabled = true

        return label
    }()
}
