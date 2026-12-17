//
//  ContactProfileBlockCell.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

class ContactProfileBlockCell: BaseTableViewCell {

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        backgroundColor = .clear
        contentView.backgroundColor = .clear
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: UI
    override func setupSubviews() {
        contentView.addSubview(titleLabel)
    }

    override func buildConstraints() {
        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(8.0)
            make.horizontalEdges.equalToSuperview().inset(24)
        }
    }

    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .bodySmall)
        label.textColor = .error6
        label.text = "profile_blocked_status".localized
        label.numberOfLines = 0
        return label
    }()
}
