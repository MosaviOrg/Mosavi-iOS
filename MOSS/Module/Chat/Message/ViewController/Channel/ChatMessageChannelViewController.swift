//
//  ChatMessageChannelViewController.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import UIKit
import SnapKit
import MossKit

class ChatMessageChannelViewController: ChatMessageBaseViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        refreshUI()
        addObservers()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        clearChannelNotificationState()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        // Hold a weak reference to the channel VC, used for navigating back from the channel message page after blocking.
        ChannelService.activeChannelMessageViewController = self
    }

    override func performBeforeSending(_ action: (() -> Void)? = nil) -> Bool {
        return performAfterIdentityRevealIfNeeded(action)
    }

    override func shouldShowMessageMenuItem(_ type: MessageMenuType, model: MessageModel) -> Bool {
        switch type {
        case .quote, .recall:
            return canSendMessage
        case .block:
            return shouldShowBlockMessage(model)
        default:
            return super.shouldShowMessageMenuItem(type, model: model)
        }
    }

    override func canHandleMessageMenuItem(_ type: MessageMenuType, model: MessageModel) -> Bool {
        switch type {
        case .quote:
            guard canSendMessage else {
                return false
            }
            guard channelEntity?.isAllMutedForSelf != true else {
                MSAlert.showToast(title: "channel_chat_send_forbidden_all_members_muted".localized)
                return false
            }
            return true
        case .recall:
            return canSendMessage
        default:
            return super.canHandleMessageMenuItem(type, model: model)
        }
    }

    override func handleBlockMessage(model: MessageModel) {
        showBlockConfirmation(pubkey: model.userID)
    }

    // MARK: - Private

    private var canSendMessage: Bool {
        return selfMemberEntity != nil && channelEntity?.disbanded != true
    }

    private func clearChannelNotificationState() {
        // After entering the channel, clear the channel unread count maintained in the chat table.
        try? ChatOpr.shared.update(id: channelId, unreadCount: 0, isNotify: false)
        extensionService.resetChatNotificationState(chatId: channelId)
        Task {
            await extensionService.removeDeliveredNotifications(chatId: channelId)
        }
    }

    // MARK: - Data

    var channelId: String { config.chatId }

    var channelEntity: ChannelMetadataEntity?
    var selfMemberEntity: ChannelMemberEntity?
    /// Avoids duplicate submissions while the unhide request is in flight.
    var isRevealingIdentity = false

    func refreshUI() {
        let oldOnScreenName = channelEntity?.onScreenNames
        chatEntity = ChatOpr.shared.find(id: channelId)
        channelEntity = ChannelMetadataOpr.shared.find(id: channelId)
        selfMemberEntity = ChannelMemberOpr.shared.findSelf(channelId: channelId)

        navigationItem.titleView = titleView
        topView.reloadData(channelEntity: channelEntity, selfMemberEntity: selfMemberEntity)

        if channelEntity?.onScreenNames != oldOnScreenName {
            manager?.reloadMemberInfoLine()
        }

        // Show the input bar when the user is in the channel and the channel is not dissolved; muting all members is handled by switching the UI inside ChatBar.
        let canSendMessage = self.canSendMessage
        chatBar.isHidden = !canSendMessage
        chatBar.isAllMuted = canSendMessage && channelEntity?.isAllMutedForSelf == true

        bottomView.isHidden = canSendMessage
        bottomView.refreshUI(channelEntity: channelEntity)
    }

    // MARK: - UI

    override func setupSubviews() {
        super.setupSubviews()
        view.addSubview(topView)
        view.addSubview(bottomView)
        if let nx_navigationBar {
            topView.top = nx_navigationBar.bottom
        }
    }

    override func buildConstaints() {
        super.buildConstaints()

        bottomView.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.bottom.equalTo(view.safeAreaLayoutGuide.snp.bottom)
            make.height.equalTo(48.0)
        }
    }

    override var titleView: UIView? {
        let view = UIView()
        let hasRemark = channelEntity?.remark?.isEmpty == false
        titleLabel.text = titleNameText
        countLabel.text = memberCountText
        let titleStackView = makeTitleStackView()

        if hasRemark {
            titleLabel.font = .pingFangSemibold(ofSize: .titleMedium)
            countLabel.font = .pingFangSemibold(ofSize: .titleMedium)
            subTitleLabel.text = channelEntity?.name
            view.addSubview(titleStackView)
            view.addSubview(subTitleLabel)
            titleStackView.snp.makeConstraints { make in
                make.top.equalToSuperview()
                make.centerX.equalToSuperview()
                make.left.greaterThanOrEqualToSuperview()
                make.right.lessThanOrEqualToSuperview()
                make.height.equalTo(20.0)
            }
            subTitleLabel.snp.makeConstraints { make in
                make.top.equalTo(titleStackView.snp.bottom)
                make.left.right.bottom.equalToSuperview()
            }
        } else {
            titleLabel.font = .pingFangSemibold(ofSize: .titleLarge)
            countLabel.font = .pingFangSemibold(ofSize: .titleLarge)
            view.addSubview(titleStackView)
            titleStackView.snp.makeConstraints { make in
                make.top.bottom.equalToSuperview()
                make.centerX.equalToSuperview()
                make.left.greaterThanOrEqualToSuperview()
                make.right.lessThanOrEqualToSuperview()
            }
        }

        return view
    }

    private var titleNameText: String {
        return channelEntity?.channelName ?? channelId
    }

    private var memberCountText: String {
        let memberCount = channelEntity?.memberCount ?? ChannelMemberOpr.shared.countMembers(for: channelId) ?? 0
        return "(\(memberCount))"
    }

    private func makeTitleStackView() -> UIStackView {
        let stackView = UIStackView(arrangedSubviews: [titleLabel, countLabel])
        stackView.axis = .horizontal
        stackView.alignment = .center
        stackView.spacing = 0
        return stackView
    }

    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleLarge)
        label.textColor = .textColorPrimary
        label.numberOfLines = 1
        label.textAlignment = .center
        label.lineBreakMode = .byTruncatingTail
        label.setContentCompressionResistancePriority(.defaultHigh, for: .horizontal)
        label.setContentHuggingPriority(.defaultLow, for: .horizontal)
        return label
    }()

    lazy var countLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleLarge)
        label.textColor = .textColorPrimary
        label.numberOfLines = 1
        label.textAlignment = .left
        label.setContentCompressionResistancePriority(.required, for: .horizontal)
        label.setContentHuggingPriority(.required, for: .horizontal)
        return label
    }()

    lazy var subTitleLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .bodyExtraSmall)
        label.textColor = .textColorPrimary
        label.numberOfLines = 1
        label.textAlignment = .center
        label.lineBreakMode = .byTruncatingTail
        label.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        label.setContentHuggingPriority(.defaultLow, for: .horizontal)
        return label
    }()

    lazy var topView: ChannelMessageTopView = {
        let view = ChannelMessageTopView(channelId: channelId)
        view.delegate = self
        return view
    }()

    lazy var bottomView: ChatMessageBottomView = {
        let view = ChatMessageBottomView(channelId: channelId)
        view.isHidden = true
        return view
    }()
}
