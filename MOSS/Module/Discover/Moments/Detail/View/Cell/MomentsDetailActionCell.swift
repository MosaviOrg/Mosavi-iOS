//
//  MomentsDetailActionCell.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

class MomentsDetailActionCell: BaseTableViewCell, MomentsDetailCellProtocol {
    weak var delegate: MomentsDetailCellDelegate?

    func configure(with model: MomentsPostModel?) {
        guard let model else { return }
        actionView.updateUI(with: model)
    }

    override func setupSubviews() {
        contentView.addSubview(actionView)
    }

    override func buildConstraints() {
        actionView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(MomentsPostBaseUI.commonPadding)
            make.left.equalToSuperview().inset(MomentsPostBaseUI.Detail.contentPaddingL)
            make.right.equalToSuperview().inset(MomentsPostBaseUI.Detail.containerPaddingLR)
            make.height.equalTo(MomentsPostBaseUI.Actions.contentHeight)
        }
    }

    lazy var actionView: MomentsPostActionView = {
        let view = MomentsPostActionView()
        view.commentAction = { [weak self] in
            guard let self else { return }
            delegate?.momentsDetailCellAction(.comment, cell: self)
        }
        view.likeAction = { [weak self] in
            guard let self else { return }
            delegate?.momentsDetailCellAction(.like, cell: self)
        }
        view.unlikeAction = { [weak self] in
            guard let self else { return }
            delegate?.momentsDetailCellAction(.unlike, cell: self)
        }
        view.deleteAction = { [weak self] in
            guard let self else { return }
            delegate?.momentsDetailCellAction(.deletePost, cell: self)
        }
        return view
    }()
}
