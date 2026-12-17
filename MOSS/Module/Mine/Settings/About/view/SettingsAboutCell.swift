//
//  SettingsAboutCell.swift
//  MOSS
//

import MossClientUI

class SettingsAboutCell: BaseTableViewCell {

    var cellType: SettingsAboutCellType! {
        didSet {
            titleLabel.text = cellType.title
            topSeparatorView.isHidden = !cellType.showTopSeparator
        }
    }

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        normalColor = .bgColorContainer
        highlightedColor = .bgColorContainerActive
        selectionStyle = .none
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - UI Setup
    override func setupSubviews() {
        contentView.addSubview(titleLabel)
        contentView.addSubview(topSeparatorView)
        contentView.addSubview(bottomSeparatorView)
        contentView.addSubview(rightArrow)
    }

    override func buildConstraints() {
        let paddingLeft = 16
        let paddingRight = 16

        titleLabel.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(paddingLeft)
            make.centerY.equalToSuperview()
        }

        rightArrow.snp.makeConstraints { make in
            make.right.equalToSuperview().inset(paddingRight)
            make.width.height.equalTo(SettingsBaseUI.iconWH)
            make.centerY.equalToSuperview()
        }

        topSeparatorView.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(paddingLeft)
            make.right.equalToSuperview().offset(-paddingRight)
            make.top.equalToSuperview()
            make.height.equalTo(UIDevice.onePixel)
        }

        bottomSeparatorView.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(paddingLeft)
            make.right.equalToSuperview().offset(-paddingRight)
            make.bottom.equalToSuperview()
            make.height.equalTo(UIDevice.onePixel)
        }
    }

    // MARK: - UI Components
    internal var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .bodyLarge)
        label.numberOfLines = 1
        label.textColor = .textColorPrimary
        return label
    }()

    private var topSeparatorView: UIView = {
        let view = UIView()
        view.backgroundColor = .componentStroke
        return view
    }()

    private var bottomSeparatorView: UIView = {
        let view = UIView()
        view.backgroundColor = .componentStroke
        return view
    }()

    private lazy var rightArrow: UIImageView = {
        return UIImageView(image: .rightArrow24)
    }()
}
