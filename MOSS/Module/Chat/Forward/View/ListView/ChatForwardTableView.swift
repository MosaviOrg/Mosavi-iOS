//
//  ChatForwardTableView.swift
//  MOSS
//

import UIKit

protocol ChatForwardTableViewDelegate: AnyObject {
    func didSelectedSearch()
    func didSelectedContact()
    func didSelectedGroup()
    func didSelectedChannel()

    func checkCouldSelectChat(model: ForwardChatModel) -> Bool
    func didSelectedChat(model: ForwardChatModel)
    func didUnselectedChat(model: ForwardChatModel)
}

class ChatForwardTableView: UITableView {

    weak var viewDelegate: ChatForwardTableViewDelegate?
    weak var manager: ChatForwardManager?

    // MARK: Init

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

    var stickyChatData: [ForwardChatModel] {
        return manager?.stickyChatData ?? []
    }
    var chatData: [ForwardChatModel] {
        return manager?.chatData ?? []
    }
    var showSticky: Bool = true

    var sectionType: [ChatForwardCellType] {
        var types: [ChatForwardCellType] = [.search, .contact, .group, .channel, .header]
        if stickyChatData.count > 0 {
            types.append(.stickyChat)
        }
        types.append(.chat)
        return types
    }

    // MARK: UI
    private func setupTableView() {
        backgroundColor = .bgColorContainer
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
        ChatForwardCellType.allCases.forEach { type in
            register(type.cellClass, forCellReuseIdentifier: type.cellIdentifier)
        }
        register(ChatTabStickyFooterView.self, forHeaderFooterViewReuseIdentifier: ChatTabStickyFooterView.footerIdentifier)
    }

    internal func toggleSticky() {
        showSticky = !showSticky
    }

    // MARK: - Public
    public func changeMemberState(pubkey: String, isSelected: Bool) {
        for model in stickyChatData where model.chatId == pubkey {
            if model.isEnabled {
                model.state = isSelected ? .select : .unselect
            }
        }
        for model in chatData where model.chatId == pubkey {
            if model.isEnabled {
                model.state = isSelected ? .select : .unselect
            }
        }
        reloadData()
    }
}
