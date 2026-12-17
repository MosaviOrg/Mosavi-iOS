//
//  ChatTTLTip.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

/// Burn-after-reading setting info in the chat detail navigation bar.
class ChatTTLTip: BaseView {
    let ttl: Int

    init(ttl: Int) {
        self.ttl = ttl
        super.init(frame: .zero)
    }

    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func setupSubviews() {
        addSubview(contentView)
        contentView.addSubview(clockImageView)
        contentView.addSubview(timeLabel)
        timeLabel.text = TimeUnitLocalized.localizedDurationString(ttl, precision: 0)
    }

    override func buildConstraints() {
        contentView.snp.makeConstraints { make in
            make.height.equalToSuperview()
            make.center.equalToSuperview()
            make.left.equalTo(clockImageView)
            make.right.equalTo(timeLabel)
        }
        clockImageView.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview()
            make.left.equalToSuperview()
            make.size.equalTo(16)
        }
        timeLabel.snp.makeConstraints { make in
            make.left.equalTo(clockImageView.snp.right).offset(2)
            make.right.equalToSuperview()
            make.centerY.equalTo(clockImageView)
        }
    }

    lazy var contentView: UIView = {
        return UIView()
    }()

    lazy var clockImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = .clock
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()

    lazy var timeLabel: UILabel = {
        let label = UILabel()
        label.textColor = .textColorDisabled
        label.font = .pingFangRegular(ofSize: .bodyMedium)
        label.textAlignment = .center
        return label
    }()
}
