//
//  ShareExtFileView.swift
//  MOSS
//

import MossKitExtension
import SnapKit
import UIKit

class ShareExtFileView: UIView {

    var fileURL: URL

    init(url: URL) {
        self.fileURL = url
        super.init(frame: .zero)
        setupView()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupView() {
        backgroundColor = .bgColorContainer
        self.layer.cornerRadius = 4.0

        addSubview(fileLogoView)
        addSubview(fileNameLabel)
        addSubview(fileSizeLabel)
        buildConstraints()
    }

    private func buildConstraints() {
        fileLogoView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(8)
            make.right.equalToSuperview().inset(4)
            make.width.equalTo(30)
            make.height.equalTo(38)
        }

        fileNameLabel.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(12)
            make.right.equalTo(fileLogoView.snp.left).offset(-10)
            make.centerY.equalTo(fileLogoView)
        }

        fileSizeLabel.snp.makeConstraints { make in
            make.top.equalTo(fileLogoView.snp.bottom).offset(8)
            make.left.right.equalTo(fileNameLabel)
        }
    }

    // MARK: Subview

    lazy var fileNameLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangMedium(ofSize: .titleMedium)
        label.textColor = .textColorPrimary
        label.text = fileURL.lastPathComponent
        label.numberOfLines = 2
        label.lineBreakMode = .byTruncatingMiddle
        return label
    }()

    lazy var fileSizeLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangLight(ofSize: .bodySmall)
        label.textColor = .textColorPlaceholder
        let fileSize = FileManager.getFileSize(fileURL) ?? 0
        label.text = FileManager.formatFileSize(fileSize)
        return label
    }()

    lazy var fileLogoView: UIImageView = {
        let imageView = UIImageView(image: .fileLogo)
        return imageView
    }()
}
