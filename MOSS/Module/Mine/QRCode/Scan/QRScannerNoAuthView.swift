//
//  QRScannerNoAuthView.swift
//  MOSS
//

import UIKit
import SnapKit

class QRScannerNoAuthView: UIView {

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .black
        setupSubviews()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupSubviews() {
        addSubview(contentView)
        contentView.addSubview(titleLabel)
        contentView.addSubview(settingsButton)
        
        contentView.snp.makeConstraints { make in
            make.center.width.equalToSuperview()
        }
        titleLabel.snp.makeConstraints { make in
            make.top.width.equalToSuperview()
            make.bottom.equalTo(settingsButton.snp.top).offset(-16)
        }
        settingsButton.snp.makeConstraints { make in
            make.bottom.width.equalToSuperview()
        }
    }
    
    lazy var contentView: UIView = {
        return UIView()
    }()
    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.text = "scan_qr_code_camera_off".localized
        label.font = .pingFangSemibold(ofSize: .titleExtraLarge)
        label.textColor = .white.withAlphaComponent(0.8)
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()
    lazy var settingsButton: UIButton = {
        let attributes = AttributeContainer([.font: UIFont.pingFangSemibold(ofSize: .titleExtraLarge),
                                             .foregroundColor: UIColor.brand8])
        var config = UIButton.Configuration.plain()
        config.contentInsets = .zero
        config.attributedTitle = AttributedString("scan_qr_code_camera_of_button".localized, attributes: attributes)
        let button = UIButton(configuration: config)
        button.addActionBlock { _ in
            DispatchQueue.asyncMain {
                UIApplication.openSettingsURL()
            }
        }
        return button
    }()
}
