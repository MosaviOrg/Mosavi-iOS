//
//  ChatTabTableView.swift
//  MOSS
//

import UIKit

class ChatTabTableView: UITableView {

    weak var viewDelegate: ChatTabTableViewDelegate?
    weak var manager: ChatManager?

    // MARK: Init

    deinit {
        ChatILog("ChatTabTableView deinit")
    }

    convenience init() {
        self.init(frame: .zero, style: .plain)
    }

    override init(frame: CGRect, style: UITableView.Style) {
        super.init(frame: frame, style: style)
        setupTableView()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        sendSubviewToBack(searchBackView)
        searchBackView.width = width
    }

    // MARK: Data
    let StickyChatLimit = 6

    var stickyChatData: [ChatModel] {
        return manager?.stickyChatData ?? []
    }
    var stickyUnreadChatData: [ChatModel] {
        return stickyChatData.filter { model in
            return model.badgeCount > 0
        }
    }
    var chatData: [ChatModel] {
        return manager?.chatData ?? []
    }
    var showSticky: Bool {
        return manager?.showSticky ?? true
    }

    // MARK: UI
    private func setupTableView() {
        backgroundColor = .bgColorPage
        separatorStyle = .none
        delegate = self
        dataSource = self
        sectionHeaderTopPadding = 0.0
        setupBackView()
        registerCell()
    }

    var searchBackView = UIView()
    private func setupBackView() {
        searchBackView.backgroundColor = .bgColorPage
        addSubview(searchBackView)
    }

    private func registerCell() {
        ChatTabCellType.allCases.forEach { type in
            register(type.cellClass, forCellReuseIdentifier: type.cellIdentifier)
        }
        register(ChatTabStickyFooterView.self, forHeaderFooterViewReuseIdentifier: ChatTabStickyFooterView.footerIdentifier)
    }
}
