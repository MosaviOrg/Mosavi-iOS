//
//  ChatMessageVoiceCell.swift
//  MOSS
//

import MossClientUI
import UIKit
import SnapKit
import Lottie

class ChatMessageVoiceCell: ChatMessageBaseCell, MessageVoiceModelDelegate {

    var voiceModel: MessageVoiceModel? {
        return cellModel as? MessageVoiceModel
    }

    // MARK: Play

    let blackLottieName = "voice_play_black"
    let whiteLottieName = "voice_play_white"

    var voicePlayLottieView: LottieAnimationView?
    func modelVoicePlay() {
        guard voicePlayLottieView == nil else {
            voicePlayLottieView?.play()
            voicePlayLottieView?.isHidden = false
            voiceIconView.isHidden = true
            return
        }
        let ownerSelf = cellModel?.ownerType == .`self`
        let inDarkMode = SettingsServiceInstance.isDarkInterfaceStyle
        var fileName = blackLottieName
        if !ownerSelf && inDarkMode == true {
            fileName = whiteLottieName
        }
        let filePath: String! = Bundle.main.path(forResource: fileName, ofType: "json")
        let view = LottieAnimationView(filePath: filePath)
        view.loopMode = .loop
        view.contentMode = .scaleAspectFit
        if ownerSelf {
            view.transform = CGAffineTransform(rotationAngle: .pi)
        } else {
            view.transform = CGAffineTransformIdentity
        }
        view.play()
        voiceBackView.addSubview(view)
        view.snp.makeConstraints { make in
            make.edges.equalTo(voiceIconView)
        }
        voicePlayLottieView = view
        voiceIconView.isHidden = true
        unreadRedDotView.isHidden = true
    }

    func modelVoiceStop() {
        voicePlayLottieView?.stop()
        voicePlayLottieView?.removeFromSuperview()
        voicePlayLottieView = nil
        voiceIconView.isHidden = false
    }

    // MARK: UI

    override func prepareForReuse() {
        super.prepareForReuse()
        modelVoiceStop()
        unreadRedDotView.isHidden = true
//        voiceModel?.voiceDelegate = nil
    }

    override func updateUI() {
        super.updateUI()
        voiceModel?.voiceDelegate = self
        let ownerSelf = cellModel?.ownerType == .`self`
        angleView.image = ownerSelf ? .messageAngleSelf : .messageAngleOther
        voiceBackView.backgroundColor = ownerSelf ? .brand7 : .bgColorContainer
        voiceIconView.image = ownerSelf ? .voicePlayRight18 : .voicePlayLeft18
        durationLabel.textColor = ownerSelf ? .black90 : .textColorPrimary
        durationLabel.text = voiceModel?.durationText
        rebuildConstraints()
        if voiceModel?.isPlaying == true {
            modelVoicePlay()
        } else {
            modelVoiceStop()
        }
        // Burn-after-reading messages hide the unread red dot.
        if let ttl = voiceModel?.ttl, ttl > 0 {
            unreadRedDotView.isHidden = true
        } else {
            unreadRedDotView.isHidden = voiceModel?.isPlayed == true
        }
    }

    private func rebuildConstraints() {
        let ownerSelf = cellModel?.ownerType == .`self`
        voiceBackView.snp.remakeConstraints { make in
            make.top.bottom.equalToSuperview()
            if ownerSelf {
                make.left.equalToSuperview()
                make.right.equalToSuperview().inset(MessageCellBaseUI.Text.angleWidth)
            } else {
                make.right.equalToSuperview()
                make.left.equalToSuperview().offset(MessageCellBaseUI.Text.angleWidth)
            }
        }
        angleView.snp.remakeConstraints { make in
            if voiceModel?.showsMemberInfoView == true {
                make.top.equalToSuperview().offset(MessageCellBaseUI.Text.angleMinTopOffset)
            } else {
                make.top.equalToSuperview().offset(MessageCellBaseUI.Text.angleMaxTopOffset)
            }
            make.width.equalTo(MessageCellBaseUI.Text.angleWidth)
            if ownerSelf {
                make.left.equalTo(voiceBackView.snp.right)
            } else {
                make.right.equalTo(voiceBackView.snp.left)
            }
        }
        voiceIconView.snp.remakeConstraints { make in
            make.width.height.equalTo(MessageCellBaseUI.Media.voiceIconWH)
            make.centerY.equalToSuperview()
            if ownerSelf {
                make.right.equalToSuperview().inset(MessageCellBaseUI.Media.voiceIconOffset)
            } else {
                make.left.equalToSuperview().offset(MessageCellBaseUI.Media.voiceIconOffset)
            }
        }
        durationLabel.snp.remakeConstraints { make in
            make.centerY.equalToSuperview()
            if ownerSelf {
                make.right.equalTo(voiceIconView.snp.left).offset(-4)
            } else {
                make.left.equalTo(voiceIconView.snp.right).offset(4)
            }
        }
    }

    // MARK: Subview

    override func setupSubviews() {
        super.setupSubviews()
        containerView.addSubview(voiceBackView)
        containerView.addSubview(angleView)
        voiceBackView.addSubview(voiceIconView)
        voiceBackView.addSubview(durationLabel)
        contentView.addSubview(unreadRedDotView)
    }

    override func buildConstraints() {
        super.buildConstraints()
        voiceBackView.snp.makeConstraints { make in
            make.left.top.bottom.equalToSuperview()
            make.right.equalToSuperview()
        }
        angleView.snp.makeConstraints { make in
            make.centerY.equalTo(super.avatarView)
            make.width.equalTo(MessageCellBaseUI.Text.angleWidth)
            make.left.equalTo(voiceBackView.snp.right)
        }
        voiceIconView.snp.makeConstraints { make in
            make.width.height.equalTo(MessageCellBaseUI.Media.voiceIconWH)
            make.centerY.equalToSuperview()
            make.right.equalToSuperview().inset(MessageCellBaseUI.Media.voiceIconOffset)
        }
        durationLabel.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.right.equalTo(voiceIconView.snp.left).offset(-4)
        }
        unreadRedDotView.snp.makeConstraints { make in
            make.width.height.equalTo(10.0)
            make.centerY.equalTo(containerView)
            make.left.equalTo(containerView.snp.right).offset(MessageCellBaseUI.timeOffset)
        }
    }

    lazy var voiceBackView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 4.0
        return view
    }()

    lazy var angleView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .center
        return imageView
    }()

    lazy var voiceIconView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .center
        return imageView
    }()

    lazy var durationLabel: UILabel = {
        let label = UILabel()
        label.font = CHAT_TEXT_FONT
        label.textColor = .textColorPrimary
        label.numberOfLines = 1
        return label
    }()

    lazy var unreadRedDotView: UIImageView = {
        let imageView = UIImageView(image: .voiceUnreadDot)
        imageView.isHidden = true
        return imageView
    }()
}
