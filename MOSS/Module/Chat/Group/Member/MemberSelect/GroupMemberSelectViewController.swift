//
//  GroupMemberSelectViewController.swift
//  MOSS
//

import MossClientUI
import SnapKit
import MossKit

class GroupMemberSelectViewController: BaseViewController {

    let groupId: String
    init(groupId: String) {
        self.groupId = groupId
        super.init(nibName: nil, bundle: nil)
    }

    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.leftBarButtonItem = .init(image: .closeBlack24, style: .plain, target: self, action: #selector(closeButtonAction))
        view.backgroundColor = .bgColorPage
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

    @objc func closeButtonAction() {
        navigationController?.dismiss(animated: true)
    }

    /// Subclass could override to finish action
    func didSelectMember(model: ChatMemberModel) {}

    /// Subclass could override to finish action
    func didSelectMentionAll() {}

    var viewType: GroupChatMemberListView.ViewType {
        return .mention
    }

    var searchMode: ChatMemberSearchView.Mode {
        return .groupMemberList
    }

    private func beginSearch() {
        searchBar.isHidden = false
        searchBar.becomeFirstResponder()
        navigationController?.navigationBar.isHidden = true
        nx_navigationBar?.isHidden = true
        UIView.animate(withDuration: 0.25) {
            self.searchBar.setShowsCancelButton(true, animated: true)
            self.searchBar.snp.remakeConstraints { make in
                make.left.right.equalToSuperview()
                make.height.equalTo(ChatBaseUI.Member.SearchCellHeight)
                make.top.equalToSuperview().offset(SAFE_AREA_INSETS.top)
            }
            self.memberView.snp.remakeConstraints { make in
                make.left.right.equalToSuperview()
                make.bottom.equalToSuperview()
                make.top.equalToSuperview().offset(SAFE_AREA_INSETS.top)
            }
            self.searchBar.alpha = 1.0
            self.searchView.isHidden = false
            self.view.layoutIfNeeded()
        }
    }

    private func endSearch() {
        searchBar.text = nil
        searchBar.resignFirstResponder()
        navigationController?.navigationBar.isHidden = false
        nx_navigationBar?.isHidden = false
        UIView.animate(withDuration: 0.25) {
            self.searchBar.setShowsCancelButton(false, animated: true)
            self.searchBar.snp.remakeConstraints { make in
                make.left.right.equalToSuperview()
                make.height.equalTo(ChatBaseUI.Member.SearchCellHeight)
                if let nx_navigationBar = self.nx_navigationBar {
                    make.top.equalTo(nx_navigationBar.snp.bottom)
                }
            }
            self.memberView.snp.remakeConstraints { make in
                make.left.right.equalToSuperview()
                make.bottom.equalToSuperview()
                if let nx_navigationBar = self.nx_navigationBar {
                    make.top.equalTo(nx_navigationBar.snp.bottom)
                }
            }
            self.searchBar.alpha = 0.0
            self.searchView.isHidden = true
            self.view.layoutIfNeeded()
        } completion: { _ in
            self.searchBar.isHidden = true
        }
    }

    // MARK: - UI

    override func setupSubviews() {
        view.addSubview(memberView)
        view.addSubview(searchView)
        view.addSubview(searchBar)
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
            if let nx_navigationBar {
                make.top.equalTo(nx_navigationBar.snp.bottom)
            }
            make.left.right.equalToSuperview()
            make.bottom.equalToSuperview()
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

    lazy var searchView: ChatMemberSearchView = {
        let config = ChatMemberSearchView.Configuration(mode: searchMode, chatId: groupId)
        let view = ChatMemberSearchView(config: config)
        view.delegate = self
        view.isHidden = true
        return view
    }()
}

extension GroupMemberSelectViewController: GroupChatMemberListViewDelegate {
    func didSelectedMentionAll() {
        didSelectMentionAll()
    }

    func didSelectedSearch() {
        beginSearch()
    }

    func didSelectedContact(model: ChatMemberModel) {
        didSelectMember(model: model)
    }
}

extension GroupMemberSelectViewController: MossSearchBarDelegate {
    func searchBarCancelButtonClicked(_ searchBar: MossSearchBar) {
        searchView.clearSearch()
        endSearch()
    }

    func searchBar(_ searchBar: MossSearchBar, textDidChange searchText: String) {
        let text = searchBar.text
        if isEmptyString(text) {
            searchView.clearSearch()
        } else {
            searchView.beginSearch(text: text)
        }
    }

    func searchBarSearchButtonClicked(_ searchBar: MossSearchBar) {
        searchView.beginSearch(text: searchBar.text)
    }
}

extension GroupMemberSelectViewController: ChatMemberSearchViewDelegate {
    func getSearchModelState(pubkey: String) -> ChatMemberSearchState {
        if pubkey == AccountServiceInstance()?.loginPubkey {
            return .disable
        }
        return .unselect
    }

    func searchDidCanceled() {
        endSearch()
    }

    func searchDidSelected(model searchModel: SearchUserModel) {
        let pubkey = searchModel.chatID
        let model = GroupChatMemberModel(pubkey: pubkey, groupId: groupId)
        didSelectMember(model: model)
    }
}

extension GroupMemberSelectViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorPage
    }
}
