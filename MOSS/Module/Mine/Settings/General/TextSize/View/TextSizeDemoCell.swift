//
//  TextSizeDemoCell.swift
//  MOSS
//

import MossClientUI
import Foundation
import MossKit
import SDWebImage
import SnapKit

class TextSizeDemoCell: BaseTableViewCell {

    // MARK: Life cycle

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        backgroundColor = .clear
        contentView.backgroundColor = .clear
        selectionStyle = .none
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: Update

    var textModel: MessageTextModel? {
        didSet {
            updateUI()
        }
    }

    func updateUI() {
        if let userModel = textModel?.userModel {
            avatarView.sd_setImage(with: userModel.avatarURL, placeholderImage: .defaultAvatar)
        } else {
            avatarView.image = .defaultAvatar
        }

        guard let textModel else { return }
        let ownerSelf = textModel.ownerType == .`self`
        angleView.image = ownerSelf ? .messageAngleSelf : .messageAngleOther
        textBackView.backgroundColor = ownerSelf ? .brand7 : .bgColorContainer
        textView.textColor = ownerSelf ? .black90 : .textColorPrimary
        textView.text = textModel.text
        textView.font = CHAT_TEXT_FONT

        avatarView.snp.remakeConstraints { make in
            make.top.equalToSuperview().offset(8.0)
            make.width.height.equalTo(36.0)
            if ownerSelf {
                make.right.equalToSuperview().inset(12.0)
            } else {
                make.left.equalToSuperview().offset(12.0)
            }
        }
        containerView.snp.remakeConstraints { make in
            make.top.equalTo(avatarView)
            make.size.equalTo(textModel.layoutModel.containerSize)
            if ownerSelf {
                make.right.equalTo(avatarView.snp.left).offset(-textModel.layoutModel.containerAvatarOffset)
            } else {
                make.left.equalTo(avatarView.snp.right).offset(textModel.layoutModel.containerAvatarOffset)
            }
        }
        textBackView.snp.remakeConstraints { make in
            make.top.bottom.equalToSuperview()
            if ownerSelf {
                make.left.equalToSuperview()
                make.right.equalToSuperview().inset(5.0)
            } else {
                make.right.equalToSuperview()
                make.left.equalToSuperview().offset(5.0)
            }
        }
        angleView.snp.remakeConstraints { make in
            make.centerY.equalTo(avatarView)
            make.width.equalTo(5.0)
            if ownerSelf {
                make.left.equalTo(textBackView.snp.right)
            } else {
                make.right.equalTo(textBackView.snp.left)
            }
        }
    }

    // MARK: UI

    override func setupSubviews() {
        contentView.addSubview(avatarView)
        contentView.addSubview(containerView)
        containerView.addSubview(textBackView)
        containerView.addSubview(angleView)
        textBackView.addSubview(textView)
    }

    override func buildConstraints() {
        avatarView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(8.0)
            make.right.equalToSuperview().inset(12.0)
            make.width.height.equalTo(36.0)
        }
        containerView.snp.makeConstraints { make in
            make.top.equalTo(avatarView)
            make.bottom.equalTo(avatarView)
            make.width.equalTo(200.0)
            make.right.equalTo(avatarView.snp.left).offset(-12.0)
        }
        textBackView.snp.makeConstraints { make in
            make.left.top.bottom.equalToSuperview()
            make.right.equalToSuperview()
        }
        angleView.snp.makeConstraints { make in
            make.centerY.equalTo(avatarView)
            make.width.equalTo(5.0)
            make.left.equalTo(textBackView.snp.right)
        }
        textView.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(4.0)
        }
    }

    lazy var avatarView: UIImageView = {
        let button = UIImageView()
        button.layer.cornerRadius = 4.0
        button.layer.masksToBounds = true
        return button
    }()

    lazy var containerView: UIView = {
        let view = UIView()
        return view
    }()

    lazy var textBackView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 4.0
        return view
    }()
    
    lazy var angleView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .center
        return imageView
    }()

    lazy var textView: MessageTextView = {
        let textView = MessageTextView()
        textView.backgroundColor = .clear
        textView.textContainerInset = .zero
        textView.textColor = .black90
        textView.font = CHAT_TEXT_FONT
        textView.isEditable = false
        textView.isSelectable = false
        textView.isScrollEnabled = false
        textView.kbMoving.enable = false
        return textView
    }()
}
