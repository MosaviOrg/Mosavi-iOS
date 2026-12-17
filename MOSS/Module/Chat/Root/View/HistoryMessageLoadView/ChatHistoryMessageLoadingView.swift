//
//  ChatHistoryMessageLoadingView.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

class ChatHistoryMessageLoadingView: BaseView {

    override func setupSubviews() {
        addSubview(activityIndicator)
        addSubview(textLabel)
    }

    override func buildConstraints() {
        activityIndicator.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(8)
            make.centerY.equalToSuperview()
            // make.width.height.equalTo(24)  // Set the indicator size
        }
        textLabel.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview()
            make.left.equalTo(activityIndicator.snp.right).offset(8)
            make.right.equalToSuperview().inset(8)
        }
    }

    func startAnimating() {
        activityIndicator.startAnimating()
    }

    func stopAnimating() {
        activityIndicator.stopAnimating()
    }

    lazy var activityIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .medium)
        indicator.color = .textColorPrimary
        indicator.hidesWhenStopped = true
        return indicator
    }()

    lazy var textLabel: UILabel = {
        let label = UILabel()
        label.text = "chats_syncing_history_banner_tip".localized
        label.textColor = .textColorPrimary
        label.font = .pingFangRegular(ofSize: .bodyMedium)
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()
}
