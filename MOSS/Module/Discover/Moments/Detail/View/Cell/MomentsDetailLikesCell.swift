//
//  MomentsDetailLikesCell.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

class MomentsDetailLikesCell: BaseTableViewCell, MomentsDetailCellProtocol {
    weak var delegate: MomentsDetailCellDelegate?

    func configure(with model: MomentsPostModel?) {
        guard let model else { return }
        likesView.update(likesModel: model.likesModel)
        // Show the divider when there are comments
        separatorLine.isHidden = model.repliesCount == 0
    }

    override func setupSubviews() {
        contentView.addSubview(likesView)
        contentView.addSubview(separatorLine)
    }

    override func buildConstraints() {
        likesView.snp.makeConstraints { make in
            make.top.equalToSuperview()
            make.left.equalToSuperview().offset(MomentsPostBaseUI.Detail.containerPaddingLR)
            make.right.equalToSuperview().offset(-MomentsPostBaseUI.Detail.containerPaddingLR)
            make.bottom.equalToSuperview()
        }
        separatorLine.snp.makeConstraints { make in
            make.left.right.equalTo(likesView)
            make.bottom.equalToSuperview()
            make.height.equalTo(UIDevice.onePixel)
        }
    }

    lazy var likesView: MomentsDetailLikesCollectionView = {
        let view = MomentsDetailLikesCollectionView()
        return view
    }()
}
