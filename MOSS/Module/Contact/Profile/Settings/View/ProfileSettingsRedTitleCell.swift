//
//  ProfileSettingsRedTitleCell.swift
//  MOSS
//

import MossClientUI
import UIKit
import SnapKit

class ProfileSettingsRedTitleCell: ProfileSettingsBaseCell {

    override func setupSubviews() {
        super.setupSubviews()
        titleLabel.textAlignment = .center
        titleLabel.textColor = .error6
        arrowIcon.isHidden = true
    }

    override func buildConstraints() {
        super.buildConstraints()
        titleLabel.snp.remakeConstraints { make in
            make.center.equalToSuperview()
        }
    }
    
}
