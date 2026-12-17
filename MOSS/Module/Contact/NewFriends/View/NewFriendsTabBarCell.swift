//
//  NewFriendsTabBarCell.swift
//  MOSS
//

import MossClientUI
import UIKit
import SnapKit
import MossKit

class NewFriendsTabBarCell: BaseTableViewCell {

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.backgroundColor = .bgColorContainer
        contentView.isHidden = true
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    var tabBarTypeDidChanged: ((NewFriendsTabBarType) -> Void)?
    var selectedType: NewFriendsTabBarType = .selfApp {
        didSet {
            updateUI()
        }
    }
    
    private func updateUI() {
        if selectedType == .selfApp {
            selfAppButton.titleColor = NewFriendsTabBarType.selectedColor
            otherAppButton.titleColor = NewFriendsTabBarType.normalColor
        } else if selectedType == .otherApp {
            selfAppButton.titleColor = NewFriendsTabBarType.normalColor
            otherAppButton.titleColor = NewFriendsTabBarType.selectedColor
        }
        selectedLine.snp.remakeConstraints { make in
            let button = selectedType == .selfApp ? selfAppButton : otherAppButton
            make.centerX.equalTo(button)
            make.bottom.equalTo(separatorLine.snp.top)
            make.width.equalTo(button).inset(-2)
            make.height.equalTo(NewFriendsBaseUI.tabBarLineHeight)
        }
    }
    
    // MARK: Action
    @objc private func selfAppButtonAction() {
        if selectedType == .selfApp {
            return
        }
        selectedType = .selfApp
        self.tabBarTypeDidChanged?(selectedType)
    }
    
    @objc private func otherAppButtonAction() {
        if selectedType == .otherApp {
            return
        }
        selectedType = .otherApp
        self.tabBarTypeDidChanged?(selectedType)
    }
    
    // MARK: UI
    override func setupSubviews() {
        contentView.addSubview(labelView)
        labelView.addSubview(selfAppButton)
        labelView.addSubview(otherAppButton)
        contentView.addSubview(selectedLine)
        contentView.addSubview(separatorLine)
    }
    
    override func buildConstraints() {
        labelView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.height.equalToSuperview()
            make.left.equalTo(selfAppButton)
            make.right.equalTo(otherAppButton)
        }
        selfAppButton.snp.makeConstraints { make in
            make.left.equalToSuperview()
            make.centerY.equalToSuperview()
        }
        otherAppButton.snp.makeConstraints { make in
            make.right.equalToSuperview()
            make.centerY.equalToSuperview()
            make.left.equalTo(selfAppButton.snp.right).offset(NewFriendsBaseUI.tabBarOffset)
        }
        selectedLine.snp.makeConstraints { make in
            make.centerX.equalTo(selfAppButton)
            make.bottom.equalTo(separatorLine.snp.top)
            make.height.equalTo(NewFriendsBaseUI.tabBarLineHeight)
            make.width.equalTo(selfAppButton).inset(-2)
        }
        separatorLine.snp.makeConstraints { make in
            make.left.bottom.right.equalToSuperview()
            make.height.equalTo(UIDevice.onePixel)
        }
    }
    
    lazy var labelView: UIView = {
        return UIView()
    }()
    lazy var selfAppButton: CustomButton = {
        let button = CustomButton()
        button.titleFont = .pingFangSemibold(ofSize: .titleMedium)
        button.titleColor = NewFriendsTabBarType.selectedColor
        button.titleText = NewFriendsTabBarType.selfApp.barTitle
        button.addTarget(self, action: #selector(selfAppButtonAction), for: .touchUpInside)
        return button
    }()
    lazy var otherAppButton: CustomButton = {
        let button = CustomButton()
        button.titleFont = .pingFangSemibold(ofSize: .titleMedium)
        button.titleColor = NewFriendsTabBarType.normalColor
        button.titleText = NewFriendsTabBarType.otherApp.barTitle
        button.addTarget(self, action: #selector(otherAppButtonAction), for: .touchUpInside)
        return button
    }()
    lazy var selectedLine: UIView = {
        let view = UIView()
        view.backgroundColor = .brand7
        return view
    }()
}
