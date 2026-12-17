//
//  MomentsFeedEmptyDataCell.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import MossKit
import SnapKit

class MomentsFeedEmptyDataCell: MomentsFeedBaseCell {
    static var height: CGFloat {
        return 256
    }

    override var source: MomentsPostSource {
        didSet {
            switch source {
            case .square:
                emptyLabel.text = "moments_no_friends_posts_empty_state".localized
            case .user:
                emptyLabel.text = "moments_my_empty_try_first_moment".localized
            }
        }
    }

    override func setupSubviews() {
        super.setupSubviews()
        contentView.addSubview(emptyImageView)
        contentView.addSubview(emptyLabel)
    }

    override func buildConstraints() {
        super.buildConstraints()
        emptyImageView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalToSuperview()
            make.size.equalTo(200)
        }

        emptyLabel.snp.makeConstraints { make in
            make.top.equalTo(emptyImageView.snp.bottom).offset(12)
            make.centerX.equalToSuperview()
            make.width.lessThanOrEqualTo(240)
        }
    }

    lazy var emptyImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = .momentsEmptyData
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()

    lazy var emptyLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .bodyMedium)
        label.textColor = .textColorPlaceholder
        label.textAlignment = .center
        label.numberOfLines = 0
        label.text = "moments_no_friends_posts_empty_state".localized
        return label
    }()
}
