//
//  VoiceRecordView.swift
//  MOSS
//

import MossClientUI
import UIKit
import SnapKit
import Lottie
import MossKit

class VoiceRecordView: BaseView {

    let highlightTitle = "audio_message_panel_release_send".localized
    let cancelTitle = "audio_message_panel_release_cancel".localized
    let COUNT_DOWN_TIME: TimeInterval = 10

    override init(frame: CGRect) {
        super.init(frame: .init(origin: .zero, size: SCREEN_SIZE))
        backgroundColor = .clear
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    var recordTime: TimeInterval = 0 {
        didSet {
            updateUI()
        }
    }

    var willCancel: Bool = false {
        didSet {
            updateUI()
        }
    }

    private func updateUI() {
        if willCancel {
            topImageView.isHidden = false
            topLottieView.isHidden = true
            topLabel.isHidden = true
            bottomLabel.text = cancelTitle
        } else {
            bottomLabel.text = highlightTitle
            topImageView.isHidden = true
            let leftTime = ChatBar.MAX_RECORD_TIME - recordTime
            let leftTimeString = String(format: "%d", Int(leftTime))
            let leftTimeText = String(format: "audio_message_panel_countdown_ios".localized, leftTimeString)
            topLabel.text = leftTimeText
            if leftTime > COUNT_DOWN_TIME {
                topLottieView.isHidden = false
                topLabel.isHidden = true
                if topLottieView.isAnimationPlaying || topLottieView.isAnimationQueued {
                    return
                }
                topLottieView.play()
            } else {
                topLottieView.isHidden = true
                topLabel.isHidden = false
                topLottieView.stop()
            }
        }
    }

    // MARK: Subview

    override func setupSubviews() {
        addSubview(centerView)
        centerView.addSubview(topContentView)
        topContentView.addSubview(topLottieView)
        topContentView.addSubview(topLabel)
        topContentView.addSubview(topImageView)
        centerView.addSubview(bottomLabel)
    }

    override func buildConstraints() {
        let centerWidth = SCREEN_WIDTH * 0.85
        let centerHeight = 155.0
        centerView.snp.makeConstraints { make in
            make.width.equalTo(centerWidth)
            make.height.equalTo(centerHeight)
            make.center.equalToSuperview()
        }
        let contentWidth = centerWidth * 0.8
        topContentView.snp.makeConstraints { make in
            make.width.equalTo(contentWidth)
            make.height.equalTo(50.0)
            make.centerX.equalToSuperview()
            make.top.equalToSuperview().offset(42.0)
        }
        topLottieView.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
        topLabel.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
        topImageView.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
        bottomLabel.snp.makeConstraints { make in
            make.top.equalTo(topContentView.snp.bottom).offset(10.0)
            make.centerX.equalToSuperview()
        }
    }

    lazy var centerView: UIView = {
        let view = UIView()
        view.backgroundColor = .black90
        view.layer.cornerRadius = 8.0
        view.layer.masksToBounds = true
        return view
    }()

    lazy var bottomLabel: UILabel = {
        let label = UILabel()
        label.textColor = .white100
        label.font = .pingFangSemibold(ofSize: .titleSmall)
        label.text = highlightTitle
        return label
    }()

    lazy var topContentView: UIView = {
        return UIView()
    }()

    lazy var topLottieView: LottieAnimationView = {
        let filePath: String! = Bundle.main.path(forResource: "voice_record", ofType: "json")
        let view = LottieAnimationView(filePath: filePath)
        view.loopMode = .loop
        view.contentMode = .scaleAspectFit
        return view
    }()

    lazy var topLabel: UILabel = {
        let label = UILabel()
        label.textColor = .white100
        label.font = .pingFangSemibold(ofSize: .titleExtraLarge)
        label.isHidden = true
        return label
    }()

    lazy var topImageView: UIImageView = {
        let imageView = UIImageView(image: .voiceRecordCancel)
        imageView.isHidden = true
        return imageView
    }()
}
