//
//  MomentsMessageAllButtonCell.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

/// "More" button in the interaction message list
class MomentsMessageAllButtonCell: BaseTableViewCell {
    static var cellHeight: CGFloat {
        return 20 * 2 + 20
    }

    var onAllLabelTapped: (() -> Void)?

    @objc func allLabelTapped() {
        onAllLabelTapped?()
    }

    override func setupSubviews() {
        super.setupSubviews()
        contentView.addSubview(allLabel)
    }

    override func buildConstraints() {
        allLabel.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview().inset(20)
            make.centerX.equalToSuperview()
            make.height.equalTo(20)
        }
    }

    lazy var allLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .bodyMedium)
        label.textColor = .textColorMoments
        label.textAlignment = .center
        label.text = "moments_interactions_list_all_view_title".localized

        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(allLabelTapped))
        label.addGestureRecognizer(tapGesture)
        label.isUserInteractionEnabled = true

        return label
    }()
}
