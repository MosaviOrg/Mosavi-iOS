//
//  GroupMemberMultiSelectViewController.swift
//  MOSS
//

import MossClientUI
import NXNavigationExtension
import SnapKit
import MossKit

class GroupMemberMultiSelectViewController: BaseViewController {

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    let groupId: String
    init(groupId: String) {
        self.groupId = groupId
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .bgColorPage
        navigationItem.leftBarButtonItem = .init(image: .closeBlack24, style: .plain, target: self, action: #selector(closeButtonAction))
        addKeyboardObserver()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.navigationBar.isHidden = false
        nx_navigationBar?.isHidden = false
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if searchBar.isHidden == false {
            navigationController?.navigationBar.isHidden = true
            nx_navigationBar?.isHidden = true
        }
    }

    /// Subclass can override to provide custom behavior
    @objc func finishMultiSelect() {}

    /// for override member list model state, default unselect
    func memberModelState(pubkey: String) -> ChatMemberModel.State {
        return .unselect
    }

    /// for override search list model state, default unselect
    func searchModelState(pubkey: String) -> ChatMemberSearchState {
        if pubkey == AccountServiceInstance()?.loginPubkey {
            return .disable
        }
        if bottomView.selectedModels.contains(where: { $0.bottomChatId == pubkey }) {
            return .select
        }
        return .unselect
    }

    /// Business validation before selecting a candidate member; returning false keeps it unselected.
    func shouldSelectMember(pubkey: String) -> Bool {
        return true
    }

    @objc func closeButtonAction() {
        navigationController?.dismiss(animated: true)
    }

    var viewType: GroupChatMemberListView.ViewType {
        return .remove
    }

    var searchMode: ChatMemberSearchView.Mode {
        return .groupRemove
    }

    /// Subclasses can provide a tip area pinned below the navigation bar; it is hidden by default so other member multi-select pages are unaffected.
    var memberListFixedHeaderView: UIView? {
        return nil
    }

    // MARK: - Observer

    @objc override func keyboardWillShow(notification: Notification) {
        guard let userInfo = notification.userInfo,
              let keyboardFrame = userInfo[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else {
            return
        }
        UIView.animate(withDuration: 0.25) {
            self.bottomView.snp.remakeConstraints { make in
                make.left.right.equalToSuperview()
                make.bottom.equalToSuperview().inset(keyboardFrame.height)
                make.height.equalTo(ChatSelectBottomView.height)
            }
            self.view.layoutIfNeeded()
        }
    }

    @objc override func keyboardWillHide(notification: Notification) {
        UIView.animate(withDuration: 0.25) {
            self.bottomView.snp.remakeConstraints { make in
                make.left.right.equalToSuperview()
                make.bottom.equalToSuperview().inset(SAFE_AREA_INSETS.bottom)
                make.height.equalTo(ChatSelectBottomView.height)
            }
            self.view.layoutIfNeeded()
        }
    }

    // MARK: - UI

    override func setupSubviews() {
        view.addSubview(memberView)
        if let memberListFixedHeaderView {
            // The fixed tip is a sibling of the list, so its position stays unchanged while the list scrolls.
            view.addSubview(memberListFixedHeaderView)
        }
        view.addSubview(searchView)
        view.addSubview(searchBar)
        view.addSubview(bottomBackView)
        view.addSubview(bottomView)
    }

    override func buildConstaints() {
        searchBar.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            if let nx_navigationBar {
                make.top.equalTo(nx_navigationBar.snp.bottom)
            }
            make.height.equalTo(ChatBaseUI.Member.SearchCellHeight)
        }
        memberView.snp.makeConstraints { make in
            if let memberListFixedHeaderView {
                make.top.equalTo(memberListFixedHeaderView.snp.bottom)
            } else if let nx_navigationBar {
                make.top.equalTo(nx_navigationBar.snp.bottom)
            }
            make.left.right.equalToSuperview()
            make.bottom.equalTo(bottomBackView.snp.top)
        }
        bottomBackView.snp.makeConstraints { make in
            make.left.bottom.right.equalToSuperview()
            make.height.equalTo(ChatSelectBottomView.height + SAFE_AREA_INSETS.bottom)
        }
        bottomView.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.bottom.equalToSuperview().inset(SAFE_AREA_INSETS.bottom)
            make.height.equalTo(ChatSelectBottomView.height)
        }
        searchView.snp.makeConstraints { make in
            make.top.equalTo(searchBar.snp.bottom)
            make.left.right.bottom.equalTo(memberView)
        }
    }

    lazy var searchBar: MossSearchBar = {
        let bar = MossSearchBar()
        bar.isHidden = true
        bar.alpha = 0.0
        bar.delegate = self
        return bar
    }()

    lazy var memberView: GroupChatMemberListView = {
        let view = GroupChatMemberListView(groupId: groupId, viewType: viewType)
        view.delegate = self
        return view
    }()

    lazy var bottomBackView: UIView = {
        let view = UIView()
        view.backgroundColor = .bgColorSecondarycontainer
        return view
    }()

    lazy var bottomView: ChatSelectBottomView = {
        let view = ChatSelectBottomView()
        view.delegate = self
        return view
    }()

    lazy var searchView: ChatMemberSearchView = {
        let config = ChatMemberSearchView.Configuration(mode: searchMode, chatId: groupId)
        let view = ChatMemberSearchView(config: config)
        view.delegate = self
        view.isHidden = true
        return view
    }()

}

extension GroupMemberMultiSelectViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorPage
    }
}
