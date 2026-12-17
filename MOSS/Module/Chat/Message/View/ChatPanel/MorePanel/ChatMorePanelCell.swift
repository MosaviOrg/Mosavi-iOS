//
//  ChatMorePanelCell.swift
//  MOSS
//

import MossClientUI
import UIKit
import SnapKit

class ChatMorePanelCell: BaseCollectionViewCell {

    override var isHighlighted: Bool {
        didSet {
            imageView.backgroundColor = isHighlighted ? .bgColorEnterContainerActive : .bgColorEnterContainer
        }
    }

    var type: ChatMorePanelActionType? {
        didSet {
            if let type {
                imageView.isHidden = false
                imageView.image = type.image
                titleLabel.text = type.itemTitle
            } else {
                imageView.isHidden = true
                imageView.image = nil
                titleLabel.text = nil
            }
        }
    }

    // MARK: UI
    override func setupSubviews() {
        contentView.addSubview(imageView)
        contentView.addSubview(titleLabel)
    }

    override func buildConstraints() {
        imageView.snp.makeConstraints { make in
            make.width.height.equalTo(ChatMessageBaseUI.Panel.moreIconWH)
            make.top.centerX.equalToSuperview()
        }
        titleLabel.snp.makeConstraints { make in
            make.left.right.bottom.equalToSuperview()
        }
    }

    lazy var imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.layer.masksToBounds = true
        imageView.layer.cornerRadius = 8
        imageView.backgroundColor = .bgColorEnterContainer
        imageView.contentMode = .center
        return imageView
    }()

    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.textColor = .textColorPlaceholder
        label.font = .pingFangRegular(ofSize: .bodyExtraSmall)
        label.numberOfLines = 1
        label.textAlignment = .center
        label.adjustsFontSizeToFitWidth = true
        return label
    }()
}
