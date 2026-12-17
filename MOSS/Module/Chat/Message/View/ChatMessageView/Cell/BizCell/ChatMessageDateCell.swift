//
//  ChatMessageDateCell.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

class ChatMessageDateCell: ChatMessageBaseCell {

    var messageDateModel: MessageDateModel? {
        return cellModel as? MessageDateModel
    }

    override func updateUI() {
        super.updateUI()
        if let messageDateModel {
            dateLabel.text = messageDateModel.dateMonthDayText
        } else {
            dateLabel.text = nil
        }
    }

    override func setupSubviews() {
        super.setupSubviews()
        containerView.addSubview(dateLabel)
    }

    override func buildConstraints() {
        super.buildConstraints()
        dateLabel.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    lazy var dateLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleSmall)
        label.textColor = .textColorPlaceholder
        label.numberOfLines = 1
        label.textAlignment = .center
        return label
    }()
}
