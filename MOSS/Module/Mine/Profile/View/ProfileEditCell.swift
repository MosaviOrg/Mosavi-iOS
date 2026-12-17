//
//  ProfileEditCell.swift
//  MOSS
//

import MossClientUI
import MossClientNet
import UIKit
import SDWebImage
import SnapKit

class ProfileEditCell: BaseTableViewCell {

    enum CellType {
        case none
        case rightText
        case rightImage
        case rightIcon
    }
    
    // MARK: Property
    var cellType: CellType = .none {
         didSet {
             rightLabel.isHidden = cellType != .rightText
             rightImageView.isHidden = cellType != .rightImage
             rightIconView.isHidden = cellType != .rightIcon
         }
    }
    var leftTitle: String? {
        didSet {
            leftLabel.text = leftTitle
        }
    }
    var rightTitle: String? {
        didSet {
            rightLabel.text = rightTitle?.replacingNewlinesWithSpaces()
        }
    }
    var rightImageURL: URL? {
        didSet {
            rightImageView.sd_setImage(with: rightImageURL, placeholderImage: rightImagePlaceHolder)
        }
    }
    var rightImagePlaceHolder: UIImage? {
        didSet {
            rightImageView.sd_setImage(with: rightImageURL, placeholderImage: rightImagePlaceHolder)
        }
    }
    var rightImage: UIImage? {
        return rightImageView.image
    }
    var rightIcon: UIImage? {
        didSet {
            rightIconView.image = rightIcon
        }
    }

    // MARK: Init
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        normalColor = .bgColorContainer
        highlightedColor = .bgColorContainerActive
        selectionStyle = .none
        setupSubviews()
        buildConstraints()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func setupSubviews() {
        contentView.addSubview(leftLabel)
        contentView.addSubview(rightLabel)
        contentView.addSubview(rightImageView)
        contentView.addSubview(rightIconView)
        contentView.addSubview(rightArrow)
        contentView.addSubview(separatorLine)
    }
    
    override func buildConstraints() {
        leftLabel.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(ProfileEditBaseUI.contentLRPadding)
            make.centerY.equalToSuperview()
            make.width.equalTo(ProfileEditBaseUI.leftLabelWidth)
        }
        rightArrow.snp.makeConstraints { make in
            make.right.equalToSuperview().inset(ProfileEditBaseUI.contentLRPadding)
            make.width.height.equalTo(ProfileEditBaseUI.iconWH)
            make.centerY.equalToSuperview()
        }
        rightLabel.snp.makeConstraints { make in
            make.left.equalTo(leftLabel.snp.right).offset(8)
            make.right.equalTo(rightArrow.snp.left).offset(-8)
            make.centerY.equalToSuperview()
        }
        rightImageView.snp.makeConstraints { make in
            make.width.height.equalTo(ProfileEditBaseUI.imageWH)
            make.right.equalTo(rightArrow.snp.left).offset(-8)
            make.centerY.equalToSuperview()
        }
        rightIconView.snp.makeConstraints { make in
            make.width.height.equalTo(ProfileEditBaseUI.iconWH)
            make.right.equalTo(rightArrow.snp.left).offset(-8)
            make.centerY.equalToSuperview()
        }
        separatorLine.snp.makeConstraints { make in
            make.left.bottom.right.equalToSuperview()
            make.height.equalTo(UIDevice.onePixel)
        }
    }
 
    // MARK: Subviews
    private lazy var leftLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleMedium)
        label.textColor = .textColorSecondary
        label.adjustsFontSizeToFitWidth = true
        return label
    }()
    private lazy var rightLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .titleMedium)
        label.textColor = .textColorPlaceholder
        label.textAlignment = .right
        label.lineBreakMode = .byTruncatingTail
        return label
    }()
    private lazy var rightImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.layer.cornerRadius = 4.0
        imageView.layer.masksToBounds = true
        imageView.clipsToBounds = true
        return imageView
    }()
    private lazy var rightIconView: UIImageView = {
        return UIImageView()
    }()
    private lazy var rightArrow: UIImageView = {
        return UIImageView(image: .rightArrow24)
    }()
}
