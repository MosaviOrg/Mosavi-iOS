//
//  MomentsDetailContentCell.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

class MomentsDetailContentCell: BaseTableViewCell, MomentsDetailCellProtocol {
    weak var delegate: MomentsDetailCellDelegate?

    func configure(with model: MomentsPostModel?) {
        guard let model else { return }
        postContentView.updateUI(with: model)
    }

    override func setupSubviews() {
        contentView.addSubview(postContentView)
    }

    override func buildConstraints() {
        postContentView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(MomentsPostBaseUI.commonPadding)
            make.left.equalToSuperview().inset(MomentsPostBaseUI.Detail.contentPaddingL)
            make.right.equalToSuperview().inset(MomentsPostBaseUI.Detail.containerPaddingLR)
            make.bottom.equalToSuperview()
        }
    }

    lazy var postContentView: MomentsPostContentView = {
        let view = MomentsPostContentView()
        return view
    }()
}
