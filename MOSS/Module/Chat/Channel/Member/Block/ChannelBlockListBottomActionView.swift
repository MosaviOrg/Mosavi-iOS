//
//  ChannelBlockListBottomActionView.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

/// Channel blacklist bottom action bar.
final class ChannelBlockListBottomActionView: BaseView {
    static let actionHeight: CGFloat = 53.0
    static let height: CGFloat = actionHeight + SAFE_AREA_INSETS.bottom

    var blockAction: (() -> Void)?
    var removeAction: (() -> Void)?

    private var hasData: Bool = false

    override func setupSubviews() {
        backgroundColor = .bgColorEnter
        addSubview(separatorLine)
        addSubview(blockButton)
        addSubview(removeButton)
    }

    override func buildConstraints() {
        separatorLine.snp.makeConstraints { make in
            make.left.top.right.equalToSuperview()
            make.height.equalTo(0.3)
        }
        remakeActionButtonConstraints()
    }

    /// Switch the bottom action area layout depending on whether the list has data.
    func update(hasData: Bool) {
        guard self.hasData != hasData else { return }
        self.hasData = hasData
        remakeActionButtonConstraints()
    }

    @objc
    private func blockButtonAction() {
        blockAction?()
    }

    @objc
    private func removeButtonAction() {
        removeAction?()
    }

    private func remakeActionButtonConstraints() {
        removeButton.isHidden = !hasData

        if hasData {
            blockButton.snp.remakeConstraints { make in
                make.left.equalToSuperview().offset(15.0)
                make.top.equalToSuperview()
                make.height.equalTo(Self.actionHeight)
            }
            removeButton.snp.remakeConstraints { make in
                make.right.equalToSuperview().offset(-15.0)
                make.top.equalToSuperview()
                make.height.equalTo(Self.actionHeight)
            }
        } else {
            blockButton.snp.remakeConstraints { make in
                make.centerX.equalToSuperview()
                make.top.equalToSuperview()
                make.height.equalTo(Self.actionHeight)
            }
            removeButton.snp.remakeConstraints { make in
                make.right.equalToSuperview().offset(-15.0)
                make.top.equalToSuperview()
                make.height.equalTo(Self.actionHeight)
            }
        }
    }

    private lazy var separatorLine: UIView = {
        let view = UIView()
        view.backgroundColor = .componentStroke
        return view
    }()

    private lazy var blockButton: CustomButton = {
        let button = CustomButton()
        button.backgroundColor = .clear
        button.titleColor = .friend3
        button.titleFont = .pingFangSemibold(ofSize: .titleSmall)
        button.titleText = "channel_profile_manage_ban_menu".localized
        button.addTarget(self, action: #selector(blockButtonAction), for: .touchUpInside)
        return button
    }()

    private lazy var removeButton: CustomButton = {
        let button = CustomButton()
        button.backgroundColor = .clear
        button.titleColor = .error6
        button.titleFont = .pingFangSemibold(ofSize: .titleSmall)
        button.titleText = "channel_profile_manage_ban_list_remove_btn".localized
        button.addTarget(self, action: #selector(removeButtonAction), for: .touchUpInside)
        return button
    }()
}
