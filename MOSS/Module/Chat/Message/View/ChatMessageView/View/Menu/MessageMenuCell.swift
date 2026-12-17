//
//  MessageMenuCell.swift
//  MOSS
//

import MossClientUI
import UIKit
import SnapKit

class MessageMenuCell: BaseCollectionViewCell {

    override init(frame: CGRect) {
        super.init(frame: frame)
        clipsToBounds = true
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    var type: MessageMenuType? {
        didSet {
            updateUI()
        }
    }

    var textHeight: CGFloat = 0 {
        didSet {
            setNeedsLayout()
            layoutIfNeeded()
        }
    }

    private func updateUI() {
        guard let type else {
            imageView.isHidden = true
            titleLabel.isHidden = true
            return
        }
        imageView.isHidden = false
        titleLabel.isHidden = false
        imageView.image = type.typeImage
        titleLabel.text = type.typeTitle
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        imageView.size = .init(width: 24.0, height: 24.0)
        imageView.centerX = width / 2.0
        imageView.top = MessageMenuBaseUI.collectionPadding

        titleLabel.width = width
        titleLabel.height = textHeight
        titleLabel.centerX = imageView.centerX
        titleLabel.top = imageView.bottom
    }

    // MARK: UI
    override func setupSubviews() {
        contentView.addSubview(imageView)
        contentView.addSubview(titleLabel)
    }

    lazy var imageView: UIImageView = {
        return UIImageView()
    }()

    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = MessageMenuBaseUI.menuFont
        label.textColor = .white100
        label.textAlignment = .center
        label.numberOfLines = 2
        label.lineBreakMode = .byClipping
        return label
    }()
}
