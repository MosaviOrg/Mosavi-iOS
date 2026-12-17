//
//  ChatMessageView.swift
//  MOSS
//

import MossClientUI
import UIKit
import SnapKit
import MJRefresh
import MossKit

class ChatMessageView: BaseView {

    weak var delegate: ChatMessageViewDelegate?
    override init(frame: CGRect) {
        super.init(frame: frame)
        let tap = UITapGestureRecognizer(target: self, action: #selector(handleTap(_:)))
        tap.cancelsTouchesInView = false
        tap.delegate = self
        addGestureRecognizer(tap)
        enableHeaderPullRefresh(enable: false)
        enableFooterLoadMore(enable: true)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutIfNeeded() {
        super.layoutIfNeeded()
        tableView.layoutIfNeeded()
    }

    // MARK: Public
    public func endMessageEditing() {
        dismissMenuView()
        delegate?.messageViewEndEditing()
    }

    // MARK: Data
    var data: [MessageModel] {
        return delegate?.messageData() ?? []
    }

    // MARK: Action
    @objc private func handleTap(_ sender: UITapGestureRecognizer) {
        let location = sender.location(in: self)
        if menuView.canHandle(location: location) {
            return
        }
        if TextViewMenuView.canHandle(location: location) {
            return
        }
        endMessageEditing()
    }

    // MARK: UI
    override func setupSubviews() {
        addSubview(tableView)
        addSubview(menuView)
    }

    override func buildConstraints() {
        tableView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    func viewWillAppear() {
        updateVisibleCells()
    }

    func viewWillDisappear() {
        endMessageEditing()
    }

    lazy var tableView: ChatMessageTableView = {
        let tableView = ChatMessageTableView(frame: .zero, style: .plain)
        tableView.delegate = self
        tableView.dataSource = self
        MessageModelType.allCases.forEach { type in
            tableView.register(type.cellClass, forCellReuseIdentifier: type.cellIdentifier)
        }
        return tableView
    }()

    /// With the list inverted, the header represents loading the latest messages.
    lazy var refreshHeader: MJRefreshNormalHeader = {
        let header = MJRefreshNormalHeader(refreshingTarget: self, refreshingAction: #selector(beginHeaderPullRefresh))
        header.setTitle("", for: .idle)
        header.setTitle("", for: .pulling)
        header.setTitle("", for: .refreshing)
        header.stateLabel?.isHidden = true
        header.lastUpdatedTimeLabel?.isHidden = true
        header.arrowView?.isHidden = true
        return header
    }()

    /// With the list inverted, the footer represents loading history messages.
    lazy var loadFooter: MJRefreshAutoNormalFooter = {
        let footer = MJRefreshAutoNormalFooter(refreshingTarget: self, refreshingAction: #selector(beginFooterLoadMore))
        footer.setTitle("", for: .idle)
        footer.setTitle("", for: .refreshing)
        footer.setTitle("", for: .noMoreData)
        footer.stateLabel?.isHidden = true
        footer.labelLeftInset = 0
        return footer
    }()

    lazy var menuView: MessageMenuView = {
        let view = MessageMenuView()
        view.isHidden = true
        view.didSelectedMenu = { [weak self] menuType in
            self?.menuViewDidSelected(type: menuType)
        }
        return view
    }()
}

extension ChatMessageView: UIGestureRecognizerDelegate {
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer,
                           shouldRequireFailureOf otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        // Long press on text is handled by the UITextView's internal gesture; the tap that dismisses the menu must wait for the long press to fail, so the menu is not dismissed immediately on release.
        return otherGestureRecognizer is UILongPressGestureRecognizer
    }
}
