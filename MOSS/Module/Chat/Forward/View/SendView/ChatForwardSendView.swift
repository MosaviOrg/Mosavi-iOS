//
//  ChatForwardSendView.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

protocol ChatForwardSendViewDelegate: AnyObject {
    func sendAction(chatModels: [ForwardChatModel], inputText: String?)
}

class ChatForwardSendView: BaseView {
    struct ConfigData {
        var selectedChat: [ForwardChatModel]
        var sharedData: ForwardSharedData
    }

    weak var delegate: ChatForwardSendViewDelegate?

    let configData: ConfigData
    init(with configData: ConfigData) {
        self.configData = configData
        super.init(frame: .init(origin: .zero, size: SCREEN_SIZE))
        setupKeyboardObservers()
        reloadData()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    func reloadData() {
        tableView.reloadData(
            chatModels: configData.selectedChat,
            sharedData: configData.sharedData
        )
    }

    // MARK: - Public

    public func showInView(view: UIView) {
        view.addSubview(self)
        backgroundView.alpha = 0
        contentView.transform = .init(translationX: 0, y: contentViewHeight)
        UIView.animate(withDuration: 0.25) { [weak self] in
            guard let self else { return }
            backgroundView.alpha = 1.0
            contentView.transform = .identity
        }
    }

    public func dismiss() {
        UIView.animate(withDuration: 0.25, animations: { [weak self] in
            guard let self else { return }
            backgroundView.alpha = 0
            contentView.transform = .init(translationX: 0, y: contentViewHeight)
        }, completion: { [weak self] _ in
            guard let self else { return }
            removeFromSuperview()
        })
    }

    // MARK: - UI

    let topViewHeight: CGFloat = 36
    let inputViewHeight: CGFloat = 64
    let bottomViewHeight: CGFloat = 64
    let bottomPadding: CGFloat = 60 + SAFE_AREA_INSETS.bottom

    var contentViewMaxHeight: CGFloat {
        SCREEN_HEIGHT - SAFE_AREA_INSETS.top - NAVI_BAR_HEIGHT
    }

    var tableViewMaxHeight: CGFloat {
        if keyboardHeight > 0.0 {
            return contentViewMaxHeight - keyboardHeight - topViewHeight - inputViewHeight
        }
        return contentViewMaxHeight - topViewHeight - inputViewHeight - bottomViewHeight - bottomPadding
    }

    var keyboardHeight: CGFloat = 0.0 {
        didSet {
            updateInputView()
        }
    }

    var tableViewHeight: CGFloat {
        let contentMaxHeight = ChatForwardSendTableView.contentMaxHeight(chatModels: configData.selectedChat, sharedData: configData.sharedData)
        return min(contentMaxHeight, tableViewMaxHeight)
    }

    var contentViewHeight: CGFloat {
        if keyboardHeight > 0.0 {
            return topViewHeight + tableViewHeight + keyboardHeight + inputViewHeight
        }
        return topViewHeight + tableViewHeight + inputViewHeight + bottomViewHeight + bottomPadding
    }

    func updateInputView() {
        UIView.animate(withDuration: 0.25) { [weak self] in
            guard let self else { return }
            let contentViewHeight = self.contentViewHeight
            let tableViewHeight = self.tableViewHeight
            contentView.snp.remakeConstraints { make in
                make.left.bottom.right.equalToSuperview()
                make.height.equalTo(contentViewHeight)
            }
            tableView.snp.remakeConstraints { make in
                make.top.equalTo(self.topView.snp.bottom)
                make.left.right.equalToSuperview()
                make.height.equalTo(tableViewHeight)
            }
            if keyboardHeight > 0.0 {
                bottomView.alpha = 0
            } else {
                bottomView.alpha = 1
            }
            setNeedsLayout()
            layoutIfNeeded()
        }
    }

    // MARK: - Subviews

    override func setupSubviews() {
        addSubview(backgroundView)
        addSubview(contentView)
        contentView.addSubview(topView)
        contentView.addSubview(tableView)
        contentView.addSubview(sendInputView)
        contentView.addSubview(bottomView)
    }

    override func buildConstraints() {
        backgroundView.snp.makeConstraints { $0.edges.equalToSuperview() }
        contentView.snp.makeConstraints { make in
            make.left.bottom.right.equalToSuperview()
            make.height.equalTo(contentViewHeight)
        }
        topView.snp.makeConstraints { make in
            make.left.top.right.equalToSuperview()
            make.height.equalTo(topViewHeight)
        }
        tableView.snp.makeConstraints { make in
            make.top.equalTo(topView.snp.bottom)
            make.left.right.equalToSuperview()
            make.height.equalTo(tableViewHeight)
        }
        sendInputView.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalTo(tableView.snp.bottom)
            make.height.equalTo(inputViewHeight)
        }
        bottomView.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalTo(sendInputView.snp.bottom)
            make.height.equalTo(bottomViewHeight)
        }
    }

    private let backgroundView: UIView = {
        let view = UIView()
        view.backgroundColor = .black26
        return view
    }()

    private let contentView: UIView = {
        let view = UIView()
        view.backgroundColor = .bgColorPage
        view.layer.cornerRadius = 12
        view.layer.masksToBounds = true
        view.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        return view
    }()

    lazy var topView: ChatForwardSendTopView = {
        let topView = ChatForwardSendTopView()
        return topView
    }()

    lazy var tableView: ChatForwardSendTableView = {
        let tableView = ChatForwardSendTableView()
        return tableView
    }()

    lazy var sendInputView: ChatForwardSendInputView = {
        let inputView = ChatForwardSendInputView()
        return inputView
    }()

    lazy var bottomView: ChatForwardSendBottomView = {
        let bottomView = ChatForwardSendBottomView()
        bottomView.cancelAction = { [weak self] in
            self?.dismiss()
        }
        bottomView.sendAction = { [weak self] in
            guard let self = self else { return }
            dismiss()
            delegate?.sendAction(
                chatModels: configData.selectedChat,
                inputText: sendInputView.inputText
            )
        }
        return bottomView
    }()
}
