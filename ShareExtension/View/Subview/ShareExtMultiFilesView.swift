//
//  ShareExtMultiFilesView.swift
//  MOSS
//

import MossKitExtension
import SnapKit
import UIKit

class ShareExtMultiFilesView: UIView {

    var filesCount: Int

    init(count: Int) {
        self.filesCount = count
        super.init(frame: .zero)
        setupView()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupView() {
        backgroundColor = .bgColorContainer
        self.layer.cornerRadius = 4.0

        addSubview(multiFilesLabel)
        buildConstraintsMultiFiles()
    }

    private func buildConstraintsMultiFiles() {
        multiFilesLabel.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.leading.equalToSuperview().offset(8)
        }
    }

    // MARK: Subview

    lazy var multiFilesLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangLight(ofSize: .bodyMedium)
        label.textColor = .textColorPrimary
        label.text = "[" + "se_multi_files_forward_text_one_by_one".localized + "] \(filesCount) " + "se_multi_files_forward_suffix_one_by_one".localized
        label.textAlignment = .left
        label.numberOfLines = 0
        return label
    }()
}
