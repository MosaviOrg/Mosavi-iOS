//
//  ChatMessageBaseViewController.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import Foundation
import NXNavigationExtension
import SnapKit
import Combine
import MossKit

struct ChatMessagePageConfiguration {
    let chatId: String
    let initMessageID: String?
    let initMessageCreatedAt: Int64?

    init(chatId: String, initMessageID: String? = nil, initMessageCreatedAt: Int64? = nil) {
        self.chatId = chatId
        self.initMessageID = initMessageID
        self.initMessageCreatedAt = initMessageCreatedAt
    }
}

class ChatMessageBaseViewController: BaseViewController {

    final var lastStatus: ChatBarStatus = .none
    final var currStatus: ChatBarStatus = .none

    // MARK: Init

    static func buildMessagePage(config: ChatMessagePageConfiguration) -> ChatMessageBaseViewController? {
        guard let chatEntity = ChatOpr.shared.find(id: config.chatId) else {
            return nil
        }
        var baseVC: ChatMessageBaseViewController?
        switch chatEntity.type {
        case .dm:
            baseVC = ChatMessageDMViewController(config: config)
        case .channel:
            baseVC = ChatMessageChannelViewController(config: config)
        case .group:
            baseVC = ChatMessageGroupViewController(config: config)
        case .team:
            baseVC = ChatMessageTeamViewController(config: config)
        }
        return baseVC
    }

    let config: ChatMessagePageConfiguration
    var chatEntity: ChatEntity?
    required init(config: ChatMessagePageConfiguration) {
        self.config = config
        self.chatEntity = ChatOpr.shared.find(id: config.chatId)
        super.init(nibName: nil, bundle: nil)
        setupManager()
    }

    private(set) var manager: MessageManager?
    private func setupManager() {
        guard let chatEntity else {
            return
        }
        guard var managerConfig = MessageManagerConfiguration.default(chatId: chatEntity.id, chatType: chatEntity.type) else {
            return
        }
        managerConfig.initMessageId = config.initMessageID
        managerConfig.initMessageCreatedAt = config.initMessageCreatedAt
        manager = MessageManager(config: managerConfig)
        manager?.vc = self
    }

    private init() {
        fatalError("init() has not been implemented")
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
        unreadCancellable?.cancel()
    }

    // MARK: - Property

    var titleView: UIView? {
        return nil
    }

    var moreButtonImage: UIImage {
        return .moreBlack24
    }

    // MARK: - Life cycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .bgColorPage
        setupNavigation()
        setupChatBar()
        setupPanel()
        // On the first screen, only update the frame to avoid triggering extra layout before entering the view hierarchy.
        updateMessageView(needsLayout: false)
        addChatObserver()
        manager?.fetcher.initData()
    }

    private func setupNavigation() {
        navigationItem.setLeftBarButton(
            makeLeftNavigationBarButtonItem([backButton, unreadButton]),
            animated: false
        )
        navigationItem.setRightBarButton(
            makeRightNavigationBarButtonItem([moreButton]),
            animated: false
        )

        navigationItem.titleView = titleView
        observerChatUnread()
    }

    override func setupSubviews() {
        view.addSubview(messageView)
        view.addSubview(chatBarBackView)
        view.addSubview(dateTip)
    }

    override func buildConstaints() {
        guard let nx_navigationBar else {
            return
        }
        dateTip.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(nx_navigationBar.snp.bottom).offset(6.0)
            make.size.equalTo(dateTip.backView)
        }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        addKeyboardObserver()
        addAppStatusObserver()
        addStatusBarTapObserver()
        messageView.viewWillAppear()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        removeAppStatusObserver()
        removeStatusBarTapObserver()
        AudioPlayer.shared.stopPlayingAudio()
        messageView.viewWillDisappear()
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        removeKeyboardObserver()
    }

    // MARK: - Before Send

    /// Runs the original action after passing the pre-send checks.
    /// - Returns: `true` if the action was intercepted by the pre-check and `action` has not run; `false` if `action` has run.
    @discardableResult
    func performBeforeSending(_ action: (() -> Void)? = nil) -> Bool {
        action?()
        return false
    }

    // MARK: - Message Menu

    /// Subclasses decide by chat type whether to show the given message menu item.
    func shouldShowMessageMenuItem(_ type: MessageMenuType, model: MessageModel) -> Bool {
        switch type {
        case .block:
            return false
        default:
            return true
        }
    }

    /// Subclasses decide by chat type whether the given message menu item is actionable.
    func canHandleMessageMenuItem(_ type: MessageMenuType, model: MessageModel) -> Bool {
        return true
    }

    /// Subclasses handle the block action for their chat type.
    func handleBlockMessage(model: MessageModel) {}

    // MARK: - Send

    /// Before sending text, run the chat-type-specific checks first, then validate the text content.
    func sendTextMessage() {
        performBeforeSending { [weak self] in
            self?.chatBar.sendText()
        }
    }

    // MARK: - Paste

    override func canPerformAction(_ action: Selector, withSender sender: Any?) -> Bool {
        if action == #selector(paste(_:)) {
            // Only check the content type declared on the pasteboard; the actual image is read in paste(_:).
            return UIPasteboard.general.hasImages
        }
        return super.canPerformAction(action, withSender: sender)
    }

    override func paste(_ sender: Any?) {
        if let image = UIPasteboard.general.image {
            performBeforeSending { [weak self] in
                self?.showSendImageAlert(image: image)
            }
        } else {
            super.paste(sender)
        }
    }

    private func showSendImageAlert(image: UIImage) {
        ChatSendImageAlert.show(image: image) { [weak self] isOk in
            guard let self else { return }
            if isOk {
                sendImage(image: image)
            }
        }
    }

    // MARK: - Observer

    var keyboardHeight = 0.0

    override func keyboardWillShow(notification: Notification) {
        guard let userInfo = notification.userInfo,
              let keyboardFrame = userInfo[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else {
            return
        }
        updateChatBar(keyboardHeight: keyboardFrame.height)
        scrollToBottom(animated: true)
    }

    override func keyboardWillHide(notification: Notification) {
        if currStatus == .more || currStatus == .emoji {
            return
        }
        updateChatBar(keyboardHeight: 0)
    }

    private var unreadCancellable: AnyCancellable?
    private func observerChatUnread() {
        guard let rootVC = UIApplication.rootVC() as? AppRootViewController,
              let mainTabBarVC = rootVC.mainTabBarVC else {
            return
        }
        unreadCancellable = mainTabBarVC.$chatUnreadCount
            .removeDuplicates()
            .sink { [weak self] newValue in
                guard let self else { return }
                updateUnreadButton(count: newValue)
            }
    }

    // MARK: - Subviews

    let navigationButtonWH: CGFloat = 24.0
    lazy var backButton: CustomButton = {
        let button = CustomButton()
        button.image = .backBlack24
        button.addTarget(self, action: #selector(backButtonAction), for: .touchUpInside)
        button.snp.makeConstraints { make in
            make.width.height.equalTo(navigationButtonWH).priority(.high)
        }
        return button
    }()

    lazy var unreadButton: CustomButton = {
        let button = CustomButton()
        button.isHidden = true
        button.titleColor = .white100
        button.titleFont = .pingFangRegular(ofSize: .titleSmall)
        button.backgroundColor = .gray6
        button.layer.cornerRadius = navigationButtonWH / 2.0
        button.layer.masksToBounds = true
        button.addTarget(self, action: #selector(backButtonAction), for: .touchUpInside)
        button.snp.makeConstraints { make in
            make.width.height.equalTo(navigationButtonWH).priority(.high)
        }
        return button
    }()

    lazy var moreButton: CustomButton = {
        let button = CustomButton()
        button.image = moreButtonImage
        button.addTarget(self, action: #selector(moreButtonAction), for: .touchUpInside)
        return button
    }()

    lazy var dateTip: ChatDateTip = {
        let tip = ChatDateTip()
        tip.date = nil
        return tip
    }()

    lazy var messageView: ChatMessageView = {
        let messageView = ChatMessageView()
        messageView.delegate = self
        messageView.isHidden = true
        // The list is inverted; loading newer messages is disabled by default and enabled when entering from message search.
        if config.initMessageID != nil {
            messageView.enableHeaderPullRefresh(enable: true)
        }
        return messageView
    }()

    lazy var chatBarBackView: UIView = {
        let view = UIView()
        view.backgroundColor = .bgColorEnter
        return view
    }()
}

extension ChatMessageBaseViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorPage
    }
    override var nx_shadowColor: UIColor? {
        return .bgColorSecondarycontainerActive
    }
}
