//
//  GroupCallVersionTipsView.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

/// Pinned banner reminding group voice call participants to update their client version.
final class GroupCallVersionTipsView: BaseView {

    /// Minimum banner height from the design; the view may grow downward when localized text wraps.
    static let minimumHeight: CGFloat = 46

    override func setupSubviews() {
        backgroundColor = .warning1
        layer.cornerRadius = 4
        layer.masksToBounds = true
        addSubview(tipsImageView)
        addSubview(tipsLabel)
    }

    override func buildConstraints() {
        tipsImageView.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(10)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(20)
        }
        tipsLabel.snp.makeConstraints { make in
            make.left.equalTo(tipsImageView.snp.right).offset(10)
            make.right.equalToSuperview().inset(10)
            // Top and bottom insets together determine the content height, so longer localized text can expand the banner naturally.
            make.top.bottom.equalToSuperview().inset(7)
        }
    }

    // MARK: - view

    /// Orange info icon matching the design.
    private lazy var tipsImageView: UIImageView = {
        let imageView = UIImageView(image: .commonInfoTip)
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()

    /// Reminds the user to ask members who cannot join the call to update their client version.
    private lazy var tipsLabel: UILabel = {
        let label = UILabel()
        label.textColor = .gray13
        label.font = .pingFangRegular(ofSize: .bodySmall)
        label.numberOfLines = 0
        label.lineBreakMode = .byWordWrapping
        label.text = "call_group_invite_version_banner_tip".localized
        return label
    }()
}
