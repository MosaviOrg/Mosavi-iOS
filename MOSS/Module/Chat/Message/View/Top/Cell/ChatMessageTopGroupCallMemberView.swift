//
//  ChatMessageTopGroupCallMemberView.swift
//  MOSS
//

import MossClientUI
import MossClientNet
import MossClientDB
import MossKit
import SnapKit
import SDWebImage

class ChatMessageTopGroupCallMemberView: BaseView {

    var members: [String] = [] {
        didSet {
            updateUI()
        }
    }

    private func updateUI() {
        stackView.arrangedSubviews.forEach { $0.removeFromSuperview() }

        guard members.count > 0 else {
            return
        }
        let stackWidth = CGFloat(members.count) * (avatarSize + spacing) - spacing
        stackView.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(offset)
            make.top.equalToSuperview().offset(offset)
            make.width.equalTo(stackWidth)
            make.height.equalTo(avatarSize)
        }

        members.forEach { pubkey in
            let imageView = UIImageView()
            imageView.contentMode = .scaleAspectFill
            imageView.layer.cornerRadius = 4.0
            imageView.layer.masksToBounds = true
            let userMetadata = UserMetadataOpr.shared.find(pubkey: pubkey)
            let avatarURL = userMetadata?.pictureURL
            imageView.sd_setImage(with: avatarURL, placeholderImage: .defaultAvatar)
            imageView.snp.makeConstraints { make in
                make.size.equalTo(CGSize(width: avatarSize, height: avatarSize))
            }
            stackView.addArrangedSubview(imageView)
        }
    }

    // MARK: - UI

    private let avatarSize: CGFloat = 20
    private let spacing: CGFloat = 2
    private let offset = 8.0

    override func setupSubviews() {
        addSubview(stackView)
        addSubview(separatorLine)
        addSubview(joinButton)
    }

    override func buildConstraints() {
        stackView.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(offset)
            make.right.equalToSuperview().offset(-offset)
            make.top.equalToSuperview().offset(offset)
            make.height.equalTo(avatarSize)
        }
        separatorLine.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(offset)
            make.right.equalToSuperview().offset(-offset)
            make.top.equalTo(stackView.snp.bottom).offset(offset)
            make.height.equalTo(UIDevice.onePixel)
        }
        joinButton.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(separatorLine.snp.bottom).offset(offset)
            make.height.equalTo(22.0)
            make.width.equalTo(separatorLine)
        }
    }

    lazy var stackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.alignment = .leading
        stackView.spacing = spacing
        return stackView
    }()

    lazy var separatorLine: UIView = {
        let view = UIView()
        view.backgroundColor = .componentStroke
        return view
    }()

    lazy var joinButton: CustomButton = {
        let button = CustomButton()
        button.titleText = "universal_join_button".localized
        button.titleColor = .brand7
        button.titleFont = .pingFangSemibold(ofSize: .titleSmall)
        return button
    }()
}
