//
//  ShareExtMenuItemView.swift
//  MOSS
//

import SnapKit
import UIKit
import MossKitExtension

protocol ShareExtMenuItemViewDelegate: AnyObject {
    func menuDidTapped()
}

class ShareExtMenuItemView: UIView {

    enum MenuType {
        case sendToChat

        var description: String {
            switch self {
            case .sendToChat:
                return "se_select_mosavi_send_to_chat".localized
            }
        }

        var iconImage: UIImage {
            switch self {
            case .sendToChat:
                return .appIcon
            }
        }
    }

    let menu: MenuType
    let isLast: Bool

    weak var delegate: ShareExtMenuItemViewDelegate?

    init(menu: MenuType, isLast: Bool = false) {
        self.menu = menu
        self.isLast = isLast
        super.init(frame: .zero)
        setupView()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    @objc private func menuDidTapped(_ sender: UITapGestureRecognizer) {
        delegate?.menuDidTapped()
    }

    private func setupView() {
        addSubview(leftIcon)
        addSubview(label)
        addSubview(lineView)
        buildConstraints()
        setupTapEvent()
    }

    private func buildConstraints() {
        leftIcon.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(24)
            make.width.height.equalTo(38.0)
            make.centerY.equalToSuperview()
        }

        label.snp.makeConstraints { make in
            make.leading.equalTo(leftIcon.snp.trailing).offset(16)
            make.centerY.equalToSuperview()
        }

        lineView.snp.makeConstraints { make in
            make.top.equalTo(leftIcon.snp.bottom)
            make.leading.equalTo(leftIcon)
            make.trailing.equalTo(self.snp.trailing)
            make.height.equalTo(UIDevice.onePixel)
        }
    }

    private func setupTapEvent() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(menuDidTapped(_:)))
        addGestureRecognizer(tapGesture)
        isUserInteractionEnabled = true
    }

    lazy var leftIcon: UIImageView = {
        let leftIcon = UIImageView(image: menu.iconImage)
        return leftIcon
    }()

    lazy var label: UILabel = {
        let label = UILabel()
        label.text = menu.description
        label.font = .pingFangRegular(ofSize: .titleMedium)
        label.textColor = .textColorSecondary
        return label
    }()

    lazy var lineView: UIView = {
        let lineView = UIView()
        lineView.backgroundColor = .componentStroke
        if isLast {
            lineView.isHidden = true
        } else {
            lineView.isHidden = false
        }
        return lineView
    }()
}
