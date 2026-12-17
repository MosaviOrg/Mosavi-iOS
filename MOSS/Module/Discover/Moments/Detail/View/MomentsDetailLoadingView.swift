//
//  MomentsDetailLoadingView.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

class MomentsDetailLoadingView: BaseView {

    override func setupSubviews() {
        addSubview(loadingView)
    }

    override func buildConstraints() {
        loadingView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(8)
            make.left.right.equalToSuperview()
            make.height.equalTo(300)
        }
    }

    lazy var loadingView: UIImageView = {
        let imageView = UIImageView()
        let image: UIImage = .momentsDetailLoadingView
        let stretchableImage = image.resizableImage(
            withCapInsets: .zero,
            resizingMode: .stretch
        )
        imageView.image = stretchableImage
        return imageView
    }()
}
