//
//  MomentsFeedBaseCell.swift
//  MOSS
//

import MossClientUI
import MossClientDB

class MomentsFeedBaseCell: BaseTableViewCell {
    var source: MomentsPostSource = .square
    weak var delegate: MomentsFeedCellDelegate?

    func cellWillDisplay(indexPath: IndexPath) {}
    func cellDidEndDisplaying(indexPath: IndexPath) {}
}
