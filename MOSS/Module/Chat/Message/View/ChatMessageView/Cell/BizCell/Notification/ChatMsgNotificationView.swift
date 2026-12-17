//
//  ChatMsgNotificationView.swift
//  MOSS
//

import MossClientUI
import SnapKit
import UIKit
import YYText

class ChatMsgNotificationView: BaseView {
    var textSize: CGSize

    init(textSize: CGSize) {
        self.textSize = textSize
        super.init(frame: .zero)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    /// Called when the YYLabel text size needs to be set; overridden.
    func updateTextSize(_ size: CGSize) {}

    override func setupSubviews() {
        super.setupSubviews()
        addSubview(notificationLabel)
    }

    override func buildConstraints() {
        super.buildConstraints()
        notificationLabel.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    lazy var notificationLabel: YYLabel = {
        let label = YYLabel()
        label.font = CHAT_NOTIFICATION_TEXT_FONT
        label.textColor = .textColorPlaceholder
        label.numberOfLines = 0
        label.textAlignment = .center
        label.isUserInteractionEnabled = true
        // Add tap to stop UIScrollView gesture
        let tapGesture = UITapGestureRecognizer()
        tapGesture.cancelsTouchesInView = false
        label.addGestureRecognizer(tapGesture)
        return label
    }()
}
