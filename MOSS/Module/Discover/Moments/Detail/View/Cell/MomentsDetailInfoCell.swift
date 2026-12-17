//
//  MomentsDetailInfoCell.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

class MomentsDetailInfoCell: BaseTableViewCell, MomentsDetailCellProtocol {
    weak var delegate: MomentsDetailCellDelegate?

    func configure(with model: MomentsPostModel?) {
        guard let model else {
            return
        }
        infoView.updateUI(with: model)
        infoView.timeLabel.text = model.normalTimeString
    }

    override func setupSubviews() {
        contentView.addSubview(infoView)
    }

    override func buildConstraints() {
        infoView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(MomentsPostBaseUI.containerPaddingTB)
            make.left.right.equalToSuperview().inset(MomentsPostBaseUI.Detail.containerPaddingLR)
            make.height.equalTo(MomentsPostBaseUI.avatarSize)
        }
    }

    lazy var infoView: MomentsPostInfoView = {
        let view = MomentsPostInfoView()
        return view
    }()
}
