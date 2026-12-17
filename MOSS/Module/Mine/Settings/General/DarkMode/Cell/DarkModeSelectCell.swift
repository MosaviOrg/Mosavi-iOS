//
//  DarkModeSelectCell.swift
//  MOSS
//

import UIKit
import SnapKit

class DarkModeSelectCell: UITableViewCell {

    static let cellIdentifier = DarkModeSelectCell.self.description()
    enum CellType: Int {
        case Light = 0
        case Dark = 1
        
        var cellTitle: String {
            switch self {
            case .Light:
                return "settings_dark_mode_light".localized
            case .Dark:
                return "settings_dark_mode_dark".localized
            }
        }
    }
    
    var type: CellType = .Light {
        didSet {
            titleLabel.text = type.cellTitle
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
    }
    
    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .titleSmall)
        label.textColor = .textColorSecondary
        return label
    }()
    
    lazy var rightImageView: UIImageView = {
        let imageView = UIImageView(image: .check24)
        imageView.isHidden = true
        return imageView
    }()
}
