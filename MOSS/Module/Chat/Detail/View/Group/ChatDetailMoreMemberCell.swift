//
//  ChatDetailMoreMemberCell.swift
//  MOSS
//

import MossClientUI
import Foundation
import SnapKit

class ChatDetailMoreMemberCell: BaseTableViewCell {

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.backgroundColor = .bgColorContainer
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - UI

    override func setupSubviews() {
        contentView.addSubview(moreView)
        moreView.addSubview(moreLabel)
        moreView.addSubview(arrowImageView)
    }

    override func buildConstraints() {
        moreView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.left.equalTo(moreLabel)
            make.right.equalTo(arrowImageView)
            make.height.equalTo(arrowImageView)
        }
        moreLabel.snp.makeConstraints { make in
            make.left.top.bottom.equalToSuperview()
            make.right.equalTo(arrowImageView.snp.left)
        }
        arrowImageView.snp.makeConstraints { make in
            make.left.equalTo(moreLabel.snp.right)
            make.right.equalToSuperview()
            make.width.height.equalTo(ChatDetailBaseUI.Content.arrowWH)
        }
    }

    lazy var moreView: UIView = {
        return UIView()
    }()

    lazy var moreLabel: UILabel = {
        let label = UILabel()
        label.textColor = .textColorPlaceholder
        label.font = .pingFangRegular(ofSize: .bodyLarge)
        label.text = "group_detail_more_member".localized
        return label
    }()

    lazy var arrowImageView: UIImageView = {
        return UIImageView(image: .rightArrow24)
    }()
}
