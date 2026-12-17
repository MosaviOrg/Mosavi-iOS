//
//  GroupChatListNotificationButton.swift
//  MOSS
//

import UIKit
import SnapKit

class GroupChatListNotificationButton: UIButton {

    override init(frame: CGRect) {
        super.init(frame: CGRect(x: 0, y: 0, width: 40, height: 40))
        setupSubviews()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupSubviews() {
        addSubview(iconImageView)
        addSubview(badgeView)

        iconImageView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.width.height.equalTo(24)
        }
        badgeView.snp.makeConstraints { make in
            make.width.height.equalTo(8)
            make.centerY.equalTo(iconImageView.snp.top)
            make.centerX.equalTo(iconImageView.snp.right)
        }
    }

    lazy var iconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = .contactGroupNotification
        imageView.isUserInteractionEnabled = false
        return imageView
    }()

    lazy var badgeView: UIView = {
        let view = UIView()
        view.backgroundColor = .error6
        view.layer.cornerRadius = 4
        view.isHidden = true
        view.isUserInteractionEnabled = false
        return view
    }()
}
