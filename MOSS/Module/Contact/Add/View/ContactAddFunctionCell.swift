//
//  ContactAddFunctionCell.swift
//  MOSS
//

import MossClientUI
import UIKit
import SnapKit

class ContactAddFunctionCell: BaseTableViewCell {

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        normalColor = .bgColorContainer
        highlightedColor = .bgColorContainerActive
        selectionStyle = .none
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    var cellType: ContactAddCellType? {
        didSet {
            if let icon = cellType?.functionIcon {
                leftIcon.image = icon
            }
            if let title = cellType?.functionTitle {
                titleLabel.text = title
            }
        }
    }
    
    // MARK: UI
    override func setupSubviews() {
        contentView.addSubview(leftIcon)
        contentView.addSubview(titleLabel)
        contentView.addSubview(rightIcon)
    }
    
    override func buildConstraints() {
        leftIcon.snp.makeConstraints { make in
            make.width.height.equalTo(ContactAddBaseUI.functionIconWH)
            make.centerY.equalToSuperview()
            make.left.equalToSuperview().offset(ContactAddBaseUI.functionLROffset)
        }
        rightIcon.snp.makeConstraints { make in
            make.width.height.equalTo(ContactAddBaseUI.functionArrowWH)
            make.centerY.equalToSuperview()
            make.right.equalToSuperview().inset(ContactAddBaseUI.functionLROffset)
        }
        titleLabel.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.left.equalTo(leftIcon.snp.right).offset(ContactAddBaseUI.functionLROffset)
            make.right.equalTo(rightIcon.snp.left).offset(-ContactAddBaseUI.functionLROffset)
        }
    }
    
    lazy var leftIcon: UIImageView = {
        return UIImageView()
    }()
    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleMedium)
        label.textColor = .textColorSecondary
        return label
    }()
    lazy var rightIcon: UIImageView = {
        return UIImageView(image: .rightArrow24)
    }()
}
