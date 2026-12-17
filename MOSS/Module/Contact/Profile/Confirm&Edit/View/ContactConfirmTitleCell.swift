//
//  ContactConfirmTitleCell.swift
//  MOSS
//

import MossClientUI
import UIKit
import SnapKit

class ContactConfirmTitleCell: BaseTableViewCell {

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.backgroundColor = .bgColorContainer
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    var cellType: ContactConfirmCellType? {
        didSet {
            titleLabel.text = cellType?.cellTitle
        }
    }
    
    override func setupSubviews() {
        contentView.addSubview(titleLabel)
    }
    
    override func buildConstraints() {
        titleLabel.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(ContactConfirmBaseUI.titleLeftOffset)
            make.bottom.equalToSuperview().inset(ContactConfirmBaseUI.titleBottomOffset)
        }
    }
    
    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.textColor = .textColorPlaceholder
        label.font = .pingFangSemibold(ofSize: .titleSmall)
        return label
    }()
}
