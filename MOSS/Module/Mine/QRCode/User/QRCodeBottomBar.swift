//
//  QRCodeBottomBar.swift
//  MOSS
//

import UIKit
import SnapKit
import MossKit

class QRCodeBottomBar: UIView {

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupSubviews()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    public var bottomBarWidth: CGFloat {
        return leftButton.width + rightButton.width + separatorLine.width + 4 * 2
    }
    
    // MARK: Layout
    override func layoutSubviews() {
        super.layoutSubviews()
        leftButton.left = 0
        leftButton.centerY = self.height / 2.0
        
        separatorLine.height = 16
        separatorLine.width = 1
        separatorLine.left = leftButton.right + 4
        separatorLine.centerY = leftButton.centerY
        
        rightButton.left = separatorLine.right + 4
        rightButton.centerY = leftButton.centerY
    }
    
    private func setupSubviews() {
        addSubview(separatorLine)
        addSubview(leftButton)
        addSubview(rightButton)
        
        leftButton.sizeToFit()
        rightButton.sizeToFit()
    }
    
    // MARK: Subviews
    lazy var separatorLine: UIView = {
        let view = UIView()
        view.backgroundColor = .brand8
        return view
    }()
    lazy var leftButton: CustomButton = {
        let button = CustomButton()
        button.titleColor = .brand8
        button.titleFont = .pingFangSemibold(ofSize: .markLarge)
        button.titleText = "share_qr_code_switch_to_scan_button".localized
        button.titleAlignment = .right
        return button
    }()
    lazy var rightButton: CustomButton = {
        let button = CustomButton()
        button.titleColor = .brand8
        button.titleFont = .pingFangSemibold(ofSize: .markLarge)
        button.titleText = "share_qr_code_share_button".localized
        button.titleAlignment = .left
        return button
    }()
}
