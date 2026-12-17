//
//  ChannelApplyViewController.swift
//  MOSS
//

import MossClientUI
import MossClientNet
import UIKit
import SnapKit
import MossKit

class ChannelApplyViewController: BaseViewController {
    struct Configuration {
        let channelId: String
        let avatarURL: URL?
        let name: String?
        let memberCount: Int?
        let introduction: String?
    }

    enum JoinMode {
        case `public`
        case anonymous
    }

    let config: Configuration
    var joinMode: JoinMode = .public {
        didSet {
            updateJoinModeUI()
        }
    }

    init(config: Configuration) {
        self.config = config
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .bgColorContainer
        updateUI()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        updateScrollEnabledIfNeeded()
    }

    private func updateUI() {
        avatarImageView.channelAvatarURL = config.avatarURL
        channelNameLabel.text = config.name?.trimmed.isEmpty == false ? config.name : "channel_terms_channel_titlecase".localized

        if let memberCount = config.memberCount, memberCount >= 0 {
            let countText = NumberFormatter.localizedString(
                from: NSNumber(value: memberCount),
                number: .decimal
            )
            memberCountLabel.text = String(format: "channel_member_count_titlecase".localized, countText)
            memberCountLabel.isHidden = false
        } else {
            memberCountLabel.text = nil
            memberCountLabel.isHidden = true
        }

        if let introduction = config.introduction?.trimmed, !introduction.isEmpty {
            introLabel.text = introduction
            introLabel.isHidden = false
        } else {
            introLabel.text = nil
            introLabel.isHidden = true
        }

        updateJoinModeUI()
    }

    private func updateJoinModeUI() {
        publicJoinCard.updateSelected(joinMode == .public)
        anonymousJoinCard.updateSelected(joinMode == .anonymous)
    }

    // MARK: - UI

    override func setupSubviews() {
        view.addSubview(bodyScrollView)
        bodyScrollView.addSubview(bodyStackView)
        view.addSubview(joinButton)
        setupBodyStackItems()
    }

    override func buildConstaints() {
        if let nx_navigationBar {
            bodyScrollView.snp.makeConstraints { make in
                make.top.equalTo(nx_navigationBar.snp.bottom)
                make.left.right.equalToSuperview()
                make.bottom.equalTo(joinButton.snp.top).offset(-10.0)
            }
        } else {
            bodyScrollView.snp.makeConstraints { make in
                make.top.equalTo(view.safeAreaLayoutGuide.snp.top)
                make.left.right.equalToSuperview()
                make.bottom.equalTo(joinButton.snp.top).offset(-10.0)
            }
        }

        bodyStackView.snp.makeConstraints { make in
            make.edges.equalTo(bodyScrollView.contentLayoutGuide)
            make.width.equalTo(bodyScrollView.frameLayoutGuide)
        }

        joinButton.snp.makeConstraints { make in
            make.horizontalEdges.equalToSuperview().inset(16.0)
            make.height.equalTo(40.0)
            make.bottom.equalToSuperview().inset(SAFE_AREA_INSETS.bottom + 24.0)
        }
    }

    private func updateScrollEnabledIfNeeded() {
        let shouldEnable = bodyStackView.bounds.height > bodyScrollView.bounds.height + 0.5
        guard bodyScrollView.isScrollEnabled != shouldEnable else { return }
        bodyScrollView.isScrollEnabled = shouldEnable
        bodyScrollView.alwaysBounceVertical = shouldEnable
        bodyScrollView.showsVerticalScrollIndicator = shouldEnable
    }

    private func setupBodyStackItems() {
        bodyStackView.addArrangedSubview(topSpacingView)
        bodyStackView.addArrangedSubview(avatarImageView)
        bodyStackView.addArrangedSubview(channelNameLabel)
        bodyStackView.addArrangedSubview(memberCountLabel)
        bodyStackView.addArrangedSubview(introLabel)
        bodyStackView.addArrangedSubview(introBottomSpacingView)
        bodyStackView.addArrangedSubview(publicJoinCard)
        bodyStackView.addArrangedSubview(anonymousJoinCard)
        bodyStackView.addArrangedSubview(bottomSpacingView)

        bodyStackView.setCustomSpacing(20.0, after: avatarImageView)
        bodyStackView.setCustomSpacing(8.0, after: channelNameLabel)
        bodyStackView.setCustomSpacing(12.0, after: memberCountLabel)
        bodyStackView.setCustomSpacing(12.0, after: publicJoinCard)

        avatarImageView.snp.makeConstraints { make in
            make.width.height.equalTo(80.0)
        }
        channelNameLabel.snp.makeConstraints { make in
            make.width.equalTo(bodyStackView.snp.width).offset(-40.0)
        }
        memberCountLabel.snp.makeConstraints { make in
            make.width.equalTo(bodyStackView.snp.width).offset(-40.0)
        }
        introLabel.snp.makeConstraints { make in
            make.width.equalTo(bodyStackView.snp.width).offset(-96.0)
        }
        publicJoinCard.snp.makeConstraints { make in
            make.width.equalTo(bodyStackView.snp.width).offset(-56.0)
            make.height.greaterThanOrEqualTo(ChannelApplyJoinOptionView.minHeight)
        }
        anonymousJoinCard.snp.makeConstraints { make in
            make.width.equalTo(bodyStackView.snp.width).offset(-56.0)
            make.height.greaterThanOrEqualTo(ChannelApplyJoinOptionView.minHeight)
        }
    }

    private lazy var bodyScrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.showsVerticalScrollIndicator = false
        scrollView.alwaysBounceVertical = false
        scrollView.isScrollEnabled = false
        return scrollView
    }()

    private lazy var bodyStackView: UIStackView = {
        let view = UIStackView()
        view.axis = .vertical
        view.alignment = .center
        view.distribution = .fill
        return view
    }()

    private lazy var topSpacingView: UIView = {
        let view = UIView()
        view.snp.makeConstraints { make in
            make.height.equalTo(44.0)
        }
        return view
    }()

    private lazy var bottomSpacingView: UIView = {
        let view = UIView()
        view.snp.makeConstraints { make in
            make.height.equalTo(20.0)
        }
        return view
    }()

    private lazy var introBottomSpacingView: UIView = {
        let view = UIView()
        view.snp.makeConstraints { make in
            make.height.equalTo(44.0)
        }
        return view
    }()

    private lazy var avatarImageView: AvatarView = {
        let view = AvatarView()
        view.channelAvatarURL = nil
        return view
    }()

    private lazy var channelNameLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .headlineSmall)
        label.textColor = .textColorPrimary
        label.textAlignment = .center
        label.numberOfLines = 2
        return label
    }()

    private lazy var memberCountLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleMedium)
        label.textColor = .textColorPlaceholder
        label.textAlignment = .center
        label.numberOfLines = 1
        return label
    }()

    private lazy var introLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .bodyLarge)
        label.textColor = .textColorSecondary
        label.textAlignment = .center
        label.numberOfLines = 3
        return label
    }()

    private lazy var publicJoinCard: ChannelApplyJoinOptionView = {
        let view = ChannelApplyJoinOptionView(style: .public)
        view.addTarget(self, action: #selector(selectPublicJoinMode), for: .touchUpInside)
        return view
    }()

    private lazy var anonymousJoinCard: ChannelApplyJoinOptionView = {
        let view = ChannelApplyJoinOptionView(style: .anonymous)
        view.addTarget(self, action: #selector(selectAnonymousJoinMode), for: .touchUpInside)
        return view
    }()

    private lazy var joinButton: CustomButton = {
        let button = CustomButton()
        button.backgroundColor = .brand7
        button.layer.cornerRadius = 4.0
        button.layer.masksToBounds = true
        button.titleFont = .pingFangSemibold(ofSize: .markLarge)
        button.titleColor = .white100
        button.titleText = "channel_preview_page_join_channel_btn".localized
        button.addTarget(self, action: #selector(joinButtonAction), for: .touchUpInside)
        return button
    }()
}

extension ChannelApplyViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorContainer
    }
}
