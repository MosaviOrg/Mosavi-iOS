//
//  ChatTabStickyFooterView.swift
//  MOSS
//

import UIKit
import SnapKit

class ChatTabStickyFooterView: UITableViewHeaderFooterView {

    static let footerIdentifier = ChatTabStickyFooterView.self.description()

    override init(reuseIdentifier: String?) {
        super.init(reuseIdentifier: reuseIdentifier)
        contentView.backgroundColor = .bgColorSecondarycontainer
        setupSubviews()
        buildConstraints()
        setupTapGesture()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    var stickyCount: Int = 0 {
        didSet {
            updateUI()
        }
    }

    var showSticky: Bool = true {
        didSet {
            updateUI()
        }
    }

    var tapAction: (() -> Void)?

    private func updateUI() {
        if showSticky {
            titleLabel.text = "chats_menu_hide_pinned_chats".localized
            rightIcon.image = .upArrow24
        } else {
            titleLabel.text = "\(stickyCount) \("chats_menu_pinned_chats".localized)"
            rightIcon.image = .downArrow24
        }
    }

    // MARK: Action
    private func setupTapGesture() {
        let tap = UITapGestureRecognizer(target: self, action: #selector(contentTapAction))
        contentView.addGestureRecognizer(tap)
    }

    @objc private func contentTapAction() {
        tapAction?()
    }

    // MARK: UI
    private func setupSubviews() {
        contentView.addSubview(leftIcon)
        contentView.addSubview(titleLabel)
        contentView.addSubview(rightIcon)
    }

    private func buildConstraints() {
        leftIcon.snp.makeConstraints { make in
            make.width.height.equalTo(ChatTabBaseUI.Sticky.iconWH)
            make.left.equalToSuperview().offset(ChatTabBaseUI.Sticky.lrPadding)
            make.centerY.equalToSuperview()
        }
        titleLabel.snp.makeConstraints { make in
            make.left.equalTo(leftIcon.snp.right).offset(ChatTabBaseUI.Sticky.offset)
            make.centerY.equalToSuperview()
        }
        rightIcon.snp.makeConstraints { make in
            make.width.height.equalTo(ChatTabBaseUI.Sticky.iconWH)
            make.right.equalToSuperview().inset(ChatTabBaseUI.Sticky.lrPadding)
            make.centerY.equalToSuperview()
        }
    }

    lazy var leftIcon: UIImageView = {
        return UIImageView(image: .chatSticky24)
    }()

    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangMedium(ofSize: .titleSmall)
        label.textColor = .textColorDisabled
        label.textAlignment = .left
        return label
    }()

    lazy var rightIcon: UIImageView = {
        return UIImageView()
    }()
}
