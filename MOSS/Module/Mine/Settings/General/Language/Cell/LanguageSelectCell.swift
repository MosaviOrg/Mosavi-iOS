//
//  LanguageSelectCell.swift
//  MOSS
//

import UIKit
import SnapKit

class LanguageSelectCell: UITableViewCell {

    static let cellIdentifier = LanguageSelectCell.self.description()
    
    var language: LanguageCellType = .en {
        didSet {
            titleLabel.text = language.cellTitle
        }
    }
    
    var hiddenSeparator: Bool = true {
        didSet {
            separatorLine.isHidden = hiddenSeparator
        }
    }
    
    override var isSelected: Bool {
        didSet {
            rightImageView.isHidden = !isSelected
        }
    }
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.backgroundColor = .bgColorContainer
        selectionStyle = .none
        setupSubviews()
        buildConstraints()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: Subview
    private func setupSubviews() {
        contentView.addSubview(titleLabel)
        contentView.addSubview(rightImageView)
        contentView.addSubview(separatorLine)
  }
    
    private func buildConstraints() {
        titleLabel.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(SettingsBaseUI.contentLRPadding + 8)
            make.centerY.equalToSuperview()
        }
        rightImageView.snp.makeConstraints { make in
            make.width.height.equalTo(24)
            make.right.equalToSuperview().inset(SettingsBaseUI.contentLRPadding)
            make.centerY.equalToSuperview()
        }
        separatorLine.snp.makeConstraints { make in
            make.left.equalTo(titleLabel)
            make.bottom.right.equalToSuperview()
            make.height.equalTo(UIDevice.onePixel)
        }
    }
    
    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleSmall)
        label.textColor = .textColorSecondary
        return label
    }()
    
    private lazy var rightImageView: UIImageView = {
        let imageView = UIImageView(image: .check24)
        imageView.isHidden = hiddenSeparator
        return imageView
    }()
    
    private lazy var separatorLine: UIView = {
        let view = UIView()
        view.backgroundColor = .componentStroke
        return view
    }()
}
