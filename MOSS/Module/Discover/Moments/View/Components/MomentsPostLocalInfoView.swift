//
//  MomentsPostLocalInfoView.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

class MomentsPostLocalInfoView: BaseView {

    var backViewTapAction: (() -> Void)?

    func updateUI(with infoModel: MomentsPostLocalInfoModel?) {
        guard let infoModel else {
            errorIconView.isHidden = true
            loadingView.isHidden = true
            loadingView.stopAnimating()
            tipLabel.text = nil
            return
        }
        switch infoModel.status {
        case .pending, .compressing, .uploading, .publishing, .succeeded:
            errorIconView.isHidden = true
            loadingView.isHidden = false
            loadingView.startAnimating()
            tipLabel.text = "moments_feed_post_send_failed_retrying".localized
        case .failed:
            errorIconView.isHidden = false
            loadingView.isHidden = true
            loadingView.stopAnimating()
            tipLabel.text = "moments_feed_post_send_failed_tap_to_retry".localized
        }
    }

    // MARK: - UI

    override func setupSubviews() {
        addSubview(backView)
        backView.addSubview(errorIconView)
        backView.addSubview(tipLabel)
        backView.addSubview(loadingView)
    }

    override func buildConstraints() {
        backView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        errorIconView.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(8.0)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(16.0)
        }
        loadingView.snp.makeConstraints { make in
            make.edges.equalTo(errorIconView)
        }
        tipLabel.snp.makeConstraints { make in
            make.left.equalTo(errorIconView.snp.right).offset(8.0)
            make.right.equalToSuperview().offset(-8.0)
            make.centerY.equalToSuperview()
        }
    }

    lazy var backView: UIView = {
        let view = UIView()
        view.backgroundColor = .bgColorBottomBackground
        view.layer.cornerRadius = 2.0
        view.layer.masksToBounds = true
        let tap = UITapGestureRecognizer.gestureRecognizer { [weak self] _ in
            self?.backViewTapAction?()
        }
        view.addGestureRecognizer(tap)
        return view
    }()

    lazy var errorIconView: UIImageView = {
        let imageView = UIImageView(image: .messageRetry24)
        imageView.isHidden = true
        return imageView
    }()

    lazy var tipLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .bodyMedium)
        label.textColor = .textColorPlaceholder
        label.numberOfLines = 1
        label.adjustsFontSizeToFitWidth = true
        return label
    }()

    lazy var loadingView: UIActivityIndicatorView = {
        let view = UIActivityIndicatorView(style: .medium)
        view.isHidden = true
        return view
    }()
}
