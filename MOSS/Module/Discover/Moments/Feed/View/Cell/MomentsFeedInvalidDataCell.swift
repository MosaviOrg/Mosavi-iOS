//
//  MomentsFeedInvalidDataCell.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

class MomentsFeedInvalidDataCell: MomentsFeedBaseCell {
    static var height: CGFloat {
        return 5
    }

    override func setupSubviews() {
        contentView.addSubview(invalidDataImageView)
    }

    override func buildConstraints() {
        invalidDataImageView.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
    }

    lazy var invalidDataImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = .momentsNoMoreData
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
}
