//
//  MomentsDetailEmptyView.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

class MomentsDetailEmptyView: BaseView {

    func updateEmptyText(_ text: String?) {
        emptyLabel.text = text ?? "moments_detail_content_not_visible".localized
    }

    override func setupSubviews() {
        super.setupSubviews()
        addSubview(emptyImageView)
        addSubview(emptyLabel)
    }

    override func buildConstraints() {
        super.buildConstraints()
        emptyImageView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalToSuperview().offset(200)
            make.size.equalTo(200)
        }

        emptyLabel.snp.makeConstraints { make in
            make.top.equalTo(emptyImageView.snp.bottom).offset(12)
            make.left.right.equalToSuperview().inset(38)
            make.centerX.equalToSuperview()
        }
    }

    lazy var emptyImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = .momentsDetailEmptyData
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()

    lazy var emptyLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .bodyMedium)
        label.textColor = .textColorPlaceholder
        label.textAlignment = .center
        label.numberOfLines = 0
        label.text = "moments_detail_content_not_visible".localized
        return label
    }()
}
