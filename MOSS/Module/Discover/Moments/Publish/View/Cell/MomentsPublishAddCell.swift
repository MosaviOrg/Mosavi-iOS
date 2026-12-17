//
//  MomentsPublishAddCell.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

class MomentsPublishAddCell: BaseCollectionViewCell {
    override func setupSubviews() {
        contentView.backgroundColor = .bgColorSecondarycontainer
        contentView.addSubview(addImageView)
    }

    override func buildConstraints() {
        addImageView.snp.makeConstraints { make in
            make.width.height.equalTo(24.0)
            make.center.equalToSuperview()
        }
    }

    lazy var addImageView: UIImageView = {
        return UIImageView(image: .momentsPublishAdd)
    }()
}
