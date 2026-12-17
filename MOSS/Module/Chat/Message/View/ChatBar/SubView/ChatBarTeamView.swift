//
//  ChatBarTeamView.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit
import UIKit

/// Chat bar for the team account detail.
class ChatBarTeamView: BaseView {

    static var viewHeight: CGFloat {
        var height = ChatMessageBaseUI.ChatBar.inputHeight
        height += ChatMessageBaseUI.ChatBar.inputTBOffset * 2.0
        return height
    }

    weak var delegate: ChatBarTeamViewDelegate?

    private override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .bgColorEnter
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - UI
    override func setupSubviews() {
        addSubview(feedbackButton)
        addSubview(separatorLine)
        addSubview(verticalSeparatorLine)
        addSubview(qaButton)
    }

    override func buildConstraints() {
        separatorLine.snp.makeConstraints { make in
            make.left.top.right.equalToSuperview()
            make.height.equalTo(UIDevice.onePixel)
        }
        verticalSeparatorLine.snp.makeConstraints { make in
            make.bottom.equalToSuperview().offset(-8)
            make.top.equalToSuperview().offset(8)
            make.width.equalTo(UIDevice.onePixel)
            make.centerX.equalToSuperview()
        }
        feedbackButton.snp.makeConstraints { make in
            make.bottom.height.equalToSuperview()
            make.left.equalToSuperview()
            make.right.equalTo(verticalSeparatorLine.snp.left)
        }
        qaButton.snp.makeConstraints { make in
            make.bottom.height.equalToSuperview()
            make.right.equalToSuperview()
            make.left.equalTo(verticalSeparatorLine.snp.right)
        }
    }
    lazy var feedbackButton: CustomButton = {
        let button = CustomButton()
        var config = UIButton.Configuration.plain()
        config.image = .chatBarFeedback
        config.baseForegroundColor = .textColorSecondary
        config.imagePadding = 4  // Spacing between image and text
        config.imagePlacement = .trailing  // Place the image to the right of the text
        config.attributedTitle = AttributedString(
            "settings_feedback".localized,
            attributes: AttributeContainer([NSAttributedString.Key.font: UIFont.pingFangRegular(ofSize: .bodyLarge)])
        )
        button.configuration = config

        button.addTarget(self, action: #selector(feedbackButtonAction), for: .touchUpInside)

        return button
    }()

    lazy var qaButton: CustomButton = {
        let button = CustomButton()
        var config = UIButton.Configuration.plain()
        config.image = .chatBarQa
        config.baseForegroundColor = .textColorSecondary
        config.imagePadding = 4  // Spacing between image and text
        config.imagePlacement = .trailing  // Place the image to the right of the text
        config.attributedTitle = AttributedString(
            "settings_faq_menu".localized,
            attributes: AttributeContainer([NSAttributedString.Key.font: UIFont.pingFangRegular(ofSize: .bodyLarge)])
        )
        button.configuration = config

        button.addTarget(self, action: #selector(qaButtonAction), for: .touchUpInside)

        return button
    }()

    lazy var separatorLine: UIView = {
        let line = UIView()
        line.backgroundColor = .componentStroke
        return line
    }()

    lazy var verticalSeparatorLine: UIView = {
        let line = UIView()
        line.backgroundColor = .componentStroke
        return line
    }()

    // MARK: - actions
    @objc func feedbackButtonAction() {
        delegate?.presentFeedbackViewController()
    }

    @objc func qaButtonAction() {
        delegate?.clickQaButton()
    }
}

protocol ChatBarTeamViewDelegate: AnyObject {
    /// Feedback button tap event.
    func presentFeedbackViewController()

    func clickQaButton()
}
