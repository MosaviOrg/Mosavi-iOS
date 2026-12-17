//
//  ChannelMemberFilterTabView.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

/// Channel member list filter tab component
final class ChannelMemberFilterTabView: BaseView {
    var didSelectType: ((ChannelMemberFilterType) -> Void)?

    private(set) var selectedType: ChannelMemberFilterType = .all

    override func setupSubviews() {
        backgroundColor = .bgColorContainer
        addSubview(allButton)
        addSubview(anonymousOnlyButton)
        addSubview(indicatorLine)
        updateButtonStyle()
    }

    override func buildConstraints() {
        snp.makeConstraints { make in
            make.height.equalTo(40.0)
        }
        allButton.snp.makeConstraints { make in
            // The indicator's left edge defaults to 16, and the indicator is 12 wider than the button on each side
            // so the button's left edge needs to be 16 + 12
            make.left.equalToSuperview().offset(28.0)
            make.top.bottom.equalToSuperview()
        }
        anonymousOnlyButton.snp.makeConstraints { make in
            // 12 + 16 + 12
            make.left.equalTo(allButton.snp.right).offset(40.0)
            make.top.bottom.equalToSuperview()
            make.right.lessThanOrEqualToSuperview().inset(8.0)
        }
        updateIndicatorConstraints(targetButton: allButton)
    }

    func setSelectedType(_ type: ChannelMemberFilterType, animated: Bool) {
        selectedType = type
        updateButtonStyle()
        let targetButton = type == .all ? allButton : anonymousOnlyButton
        updateIndicatorConstraints(targetButton: targetButton)
        let updateBlock = { self.layoutIfNeeded() }
        if animated {
            UIView.animate(withDuration: 0.2, animations: updateBlock)
        } else {
            updateBlock()
        }
    }

    private func updateIndicatorConstraints(targetButton: UIButton) {
        indicatorLine.snp.remakeConstraints { make in
            make.bottom.equalToSuperview()
            make.height.equalTo(2.0)
            make.left.equalTo(targetButton.snp.left).offset(-12.0)
            make.width.equalTo(targetButton.snp.width).offset(24.0)
        }
    }

    private func updateButtonStyle() {
        allButton.setTitleColor(
            selectedType == .all ? .brand7 : .textColorDisabled,
            for: .normal
        )
        anonymousOnlyButton.setTitleColor(
            selectedType == .hiddenOnly ? .brand7 : .textColorDisabled,
            for: .normal
        )
    }

    @objc
    private func allButtonAction() {
        guard selectedType != .all else { return }
        setSelectedType(.all, animated: true)
        didSelectType?(.all)
    }

    @objc
    private func anonymousOnlyButtonAction() {
        guard selectedType != .hiddenOnly else { return }
        setSelectedType(.hiddenOnly, animated: true)
        didSelectType?(.hiddenOnly)
    }

    private lazy var allButton: UIButton = {
        let button = UIButton(type: .custom)
        button.titleLabel?.font = .pingFangSemibold(ofSize: .bodyMedium)
        button.setTitle("channel_profile_member_list_tab_all".localized, for: .normal)
        button.addTarget(self, action: #selector(allButtonAction), for: .touchUpInside)
        return button
    }()

    private lazy var anonymousOnlyButton: UIButton = {
        let button = UIButton(type: .custom)
        button.titleLabel?.font = .pingFangSemibold(ofSize: .bodyMedium)
        button.setTitle("channel_profile_member_list_tab_invisible".localized, for: .normal)
        button.addTarget(self, action: #selector(anonymousOnlyButtonAction), for: .touchUpInside)
        return button
    }()

    private lazy var indicatorLine: UIView = {
        let view = UIView()
        view.backgroundColor = .brand7
        view.layer.cornerRadius = 1.0
        view.layer.masksToBounds = true
        return view
    }()
}
