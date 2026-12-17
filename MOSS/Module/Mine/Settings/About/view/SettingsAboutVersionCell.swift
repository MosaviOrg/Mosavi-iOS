//
//  SettingsAboutVersionCell.swift
//  MOSS
//

import MossClientUI

class SettingsAboutVersionCell: SettingsAboutCell {
    /// Marks whether a new version is available
    var hasNewVersion: Bool = false {
        didSet {
            newTagContainer.isHidden = !hasNewVersion
        }
    }

    // MARK: - UI Setup
    override func setupSubviews() {
        super.setupSubviews()
        contentView.addSubview(newTagContainer)
        newTagContainer.addSubview(newTag)
    }

    override func buildConstraints() {
        super.buildConstraints()

        newTagContainer.snp.makeConstraints { make in
            make.left.equalTo(titleLabel.snp.right).offset(8)
            make.centerY.equalToSuperview()
            make.height.equalTo(newTag).offset(4)  // 2pt padding on top and bottom
            make.width.equalTo(newTag).offset(4)  // 2pt padding on left and right
        }

        newTag.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(2)
        }

    }

    private var newTagContainer: UIView = {
        let view = UIView()
        view.backgroundColor = .brand7
        view.layer.cornerRadius = 4
        view.layer.masksToBounds = true
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private var newTag: UILabel = {
        let label = UILabel()
        label.text = "settings_about_v_info_new".localized
        label.font = .pingFangRegular(ofSize: 8)
        label.numberOfLines = 1
        label.textColor = .white
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
}
