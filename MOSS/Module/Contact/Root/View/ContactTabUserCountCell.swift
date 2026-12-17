//
//  ContactTabUserCountCell.swift
//  MOSS
//

import MossClientUI
import Foundation
import SnapKit

class ContactTabUserCountCell: BaseTableViewCell {
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.backgroundColor = .bgColorContainer
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    var count: Int = 0 {
        didSet {
            countLabel.text = "\(count) \("contacts_counts_friends".localized)"
        }
    }

    override func setupSubviews() {
        contentView.addSubview(countLabel)
    }

    override func buildConstraints() {
        countLabel.snp.makeConstraints { make in
            make.height.equalTo(20.0)
            make.centerX.top.equalToSuperview()
        }
    }

    lazy var countLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleSmall)
        label.textColor = .textColorPlaceholder
        return label
    }()
}
