//
//  ShareExtNavBar.swift
//  MOSS
//

import UIKit
import MossKitExtension
import SnapKit

class ShareExtNavBar: UIView {

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupSubviews()
        buildConstraints()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupSubviews() {
        addSubview(titleLabel)
        addSubview(closeButton)
        addSubview(topLine)
    }

    private func buildConstraints() {
        closeButton.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.leading.equalToSuperview().offset(16)
        }

        titleLabel.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }

        topLine.snp.makeConstraints { make in
            make.top.equalTo(self.snp.bottom)
            make.width.equalToSuperview()
            make.height.equalTo(UIDevice.onePixel)
        }
    }

    lazy var titleLabel: UILabel = {
        let titleLabel = UILabel()
        titleLabel.text = "se_select_mosavi_title".localized
        titleLabel.font = .pingFangSemibold(ofSize: .titleMedium)
        titleLabel.textColor = .textColorPrimary
        titleLabel.textAlignment = .center
        return titleLabel
    }()

    lazy var closeButton: UIButton = {
        let closeButton = UIButton(type: .system)
        closeButton.setTitle("universal_close_button".localized, for: .normal)
        closeButton.setTitleColor(.blue1, for: .normal)
        closeButton.titleLabel?.font = .pingFangRegular(ofSize: .titleMedium)
        return closeButton
    }()

    lazy var topLine: UIView = {
        let lineView = UIView()
        lineView.backgroundColor = .componentStroke
        return lineView
    }()

}
