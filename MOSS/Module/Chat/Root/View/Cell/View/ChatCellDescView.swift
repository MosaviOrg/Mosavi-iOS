//
//  ChatCellDescView.swift
//  MOSS
//

import MossClientUI
import UIKit
import SnapKit
import Lottie

class ChatCellDescView: BaseView {

    enum DescType {
        case none
        case draft
        case mention
        case notice
        case channelNotice
        case joinRequest
    }

    enum SendState {
        case none
        case sending
        case error
    }

    var descType: DescType = .none
    var sendState: SendState = .none

    var descText: String?
    var descColor: UIColor?

    public func prepareForReuse() {
        sendingView.stop()
    }

    public func updateUI() {
        var leftView: UIView?
        if descType != .none {
            leftView = redLabel
        }
        switch sendState {
        case .sending:
            leftView = sendingView
        case .error:
            leftView = errorImageView
        default:
            break
        }

        // update red label
        redLabel.isHidden = descType == .none
        switch descType {
        case .draft:
            redLabel.text = "[\("message_tag_drafts".localized)] "
        case .mention:
            redLabel.text = "[\("message_tag_alarm_mentioned".localized)] "
        case .notice:
            redLabel.text = "[\("message_tag_alarm_group_notice".localized)] "
        case .channelNotice:
            redLabel.text = "[\("channel_profile_announcement_entry_label".localized)] "
        case .joinRequest:
            redLabel.text = "[\("message_tag_alarm_join_request".localized)] "
        default:
            break
        }
        redLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview()
            make.centerY.equalToSuperview()
            make.width.equalTo(redLabel.intrinsicContentSize.width)
        }

        // update icon
        sendingView.isHidden = sendState != .sending
        if sendingView.isHidden {
            sendingView.stop()
        } else {
            sendingView.play()
        }
        errorImageView.isHidden = sendState != .error

        // update desc label
        descLabel.text = descText
        descLabel.textColor = descColor ?? .textColorPlaceholder
        descLabel.snp.remakeConstraints { make in
            if let leftView {
                make.left.equalTo(leftView.snp.right)
            } else {
                make.left.equalToSuperview()
            }
            make.right.equalToSuperview()
            make.height.equalToSuperview()
            make.centerY.equalToSuperview()
        }
    }

    // MARK: UI
    override func setupSubviews() {
        addSubview(redLabel)
        addSubview(sendingView)
        addSubview(errorImageView)
        addSubview(descLabel)
    }

    override func buildConstraints() {
        redLabel.snp.makeConstraints { make in
            make.left.equalToSuperview()
            make.centerY.equalToSuperview()
        }
        sendingView.snp.makeConstraints { make in
            make.width.height.equalTo(18.0)
            make.left.equalToSuperview()
            make.centerY.equalToSuperview()
        }
        errorImageView.snp.makeConstraints { make in
            make.width.height.equalTo(18.0)
            make.left.equalToSuperview()
            make.centerY.equalToSuperview()
        }
        updateUI()
    }

    lazy var redLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .bodyMedium)
        label.textColor = .error6
        return label
    }()

    lazy var sendingView: LottieAnimationView = {
        let filePath: String! = Bundle.main.path(forResource: "message_loading", ofType: "json")
        let view = LottieAnimationView(filePath: filePath)
        view.loopMode = .loop
        view.contentMode = .scaleAspectFit
        return view
    }()

    lazy var errorImageView: UIImageView = {
        return UIImageView(image: .messageRetry24)
    }()

    lazy var descLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .bodyMedium)
        label.textColor = .textColorPlaceholder
        label.numberOfLines = 1
        label.lineBreakMode = .byTruncatingTail
        return label
    }()
}
