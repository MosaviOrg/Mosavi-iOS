//
//  CallOutgoingFailureView.swift
//  MOSS
//

import MossClientUI
import MossClientNet
import MossKit
import SnapKit
import UIKit

/// DM caller failure page; only shows the profile and forwards actions, and holds no media or requests.
final class CallOutgoingFailureView: BaseView {
    /// Close and redial are forwarded after the Presenter attaches the display identifier.
    var onClose: (() -> Void)?
    var onRetry: (() -> Void)?

    /// Injects the already queried DM peer profile; when the avatar is missing, the existing default user avatar is used.
    func configure(name: String?, avatarURL: URL?, backgroundURL: URL?, message: String) {
        nameLabel.text = name
        avatarView.setImage(with: avatarURL, scene: .user)
        backgroundView.updateUI(backImageURL: backgroundURL)
        messageLabel.text = message
    }

    /// During the check only redial is locked, and the close button still allows cancelling an action not yet submitted.
    func setRetrying(_ isRetrying: Bool) {
        retryButton.isEnabled = !isRetrying
        retryButton.alpha = isRetrying ? 0.5 : 1
    }

    // MARK: - action

    /// Requests closing the current failure display.
    @objc private func closeAction() {
        onClose?()
    }

    /// Requests redialing with the original parameters; repeated actions are validated again by the Controller.
    @objc private func retryAction() {
        onRetry?()
    }

    // MARK: - UI

    override func setupSubviews() {
        // The page is mounted directly on the window and provides its own black background, not depending on the background of an external controller.
        backgroundColor = .black
        addSubview(backgroundView)
        addSubview(avatarView)
        addSubview(nameLabel)
        addSubview(messageLabel)
        addSubview(buttonRow)
        buttonRow.addArrangedSubview(closeButton)
        buttonRow.addArrangedSubview(retryButton)
        closeButton.addSubview(closeImageView)
        retryButton.addSubview(retryImageView)
    }

    override func buildConstraints() {
        backgroundView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        avatarView.snp.makeConstraints { make in
            // Prefer keeping the waiting page's top position; after the space below the prompt is compressed, reduce the top space to preserve room for text.
            make.top.equalTo(safeAreaLayoutGuide.snp.top).offset(170).priority(749)
            make.top.greaterThanOrEqualTo(safeAreaLayoutGuide.snp.top).offset(16)
            make.centerX.equalToSuperview()
            make.size.equalTo(88)
        }
        nameLabel.snp.makeConstraints { make in
            make.top.equalTo(avatarView.snp.bottom).offset(8)
            make.horizontalEdges.equalToSuperview().inset(16)
            // Extremely long text keeps UILabel's default handling, keeping a non-negative area and not pushing into the buttons below.
            make.height.greaterThanOrEqualTo(0)
        }
        messageLabel.snp.makeConstraints { make in
            make.top.greaterThanOrEqualTo(nameLabel.snp.bottom).offset(24)
            make.horizontalEdges.equalToSuperview().inset(16)
            make.height.greaterThanOrEqualTo(0)
            // The space below the prompt shrinks first, and only then does the avatar move up; keep at least 16 pt so the text does not cover the buttons.
            make.bottom.equalTo(buttonRow.snp.top).offset(-98).priority(748)
            make.bottom.lessThanOrEqualTo(buttonRow.snp.top).offset(-16)
        }
        buttonRow.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            // Shares the page bottom spacing with the DM caller waiting page, with no extra safe area added and no scrolling with content.
            make.bottom.equalToSuperview().inset(ChatCallBaseUI.Control.bottomPadding)
            make.height.equalTo(72)
        }
        for button in [closeButton, retryButton] {
            button.snp.makeConstraints { make in
                make.size.equalTo(72)
            }
        }
        closeImageView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.size.equalTo(40)
        }
        retryImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    // MARK: - view

    /// Reuses the waiting page's blurred background; this device's avatar is injected by the Presenter.
    private lazy var backgroundView = CallingCommonBackView(backImageURL: nil)
    /// Reuses the default user avatar, keeping the waiting page's 8 pt corner radius and borderless style.
    private lazy var avatarView: AvatarView = {
        let view = AvatarView()
        view.layer.cornerRadius = 8
        return view
    }()
    /// DM peer name; the font matches the DM waiting page, and long names wrap.
    private lazy var nameLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangMedium(ofSize: .titleExtraLarge)
        label.textColor = .white
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()
    /// Original API prompt, keeping 15pt, 70% white and multi-line layout.
    private lazy var messageLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .markMedium)
        label.textColor = .white.withAlphaComponent(0.7)
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()
    /// The icon and the tap area are separate, so the button still works when the icon is missing.
    private lazy var buttonRow: UIStackView = {
        let view = UIStackView()
        view.axis = .horizontal
        view.spacing = 46
        return view
    }()
    /// The close action uses a black circular tap area.
    private lazy var closeButton: UIButton = {
        let button = UIButton(type: .custom)
        button.backgroundColor = .black
        button.layer.cornerRadius = 36
        button.accessibilityLabel = "universal_close_button".localized
        button.addTarget(self, action: #selector(closeAction), for: .touchUpInside)
        return button
    }()
    /// The white close icon has been checked against the design and reuses the existing resource.
    private lazy var closeImageView: UIImageView = {
        let view = UIImageView(image: .close24)
        view.contentMode = .scaleAspectFit
        return view
    }()
    /// The redial button always keeps its full tap area.
    private lazy var retryButton: UIButton = {
        let button = UIButton(type: .custom)
        button.addTarget(self, action: #selector(retryAction), for: .touchUpInside)
        return button
    }()
    /// The green phone icon in the design is the same as the existing answer resource.
    private lazy var retryImageView: UIImageView = {
        let view = UIImageView(image: .callAccept72)
        view.contentMode = .scaleAspectFit
        return view
    }()
}
