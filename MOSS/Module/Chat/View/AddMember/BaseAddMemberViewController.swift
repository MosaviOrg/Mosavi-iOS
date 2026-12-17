//
//  BaseAddMemberViewController.swift
//  MOSS
//

import MossClientUI
import Foundation
import MossKit
import NXNavigationExtension
import SnapKit

class BaseAddMemberViewController: BaseViewController {

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    /// Conversation ID for the current scenario (used when adding members to a group/channel); `nil` when creating a group.
    var chatId: String? {
        return nil
    }

    /// Preset member pubkeys passed in from upstream (e.g. creating a group from a DM), used to disable selection / preprocess.
    var memberFromPubkey: String? {
        return nil
    }

    /// Navigation bar title.
    var pageTitle: String {
        return ""
    }

    /// Contact list mode, which controls which candidate contacts are disabled for the current flow.
    var contactListMode: ChatAddMemberContactListView.Mode {
        return .addGroupMember
    }

    /// Behavior mode of the search view.
    var searchMode: ChatMemberSearchView.Mode {
        return .contact
    }

    /// Whether the member should be shown as [disabled but selected].
    func isMemberDisabled(pubkey: String) -> Bool {
        return false
    }

    /// Whether the member should be shown as [disabled and unselected].
    func isMemberDisabledUnselected(pubkey: String) -> Bool {
        return false
    }

    /// Business check before selecting a candidate; returning false keeps it unselected.
    func shouldSelectMember(pubkey: String) -> Bool {
        return true
    }

    /// Final action after tapping the Done button; subclasses implement their own logic.
    func finishAddMember() {
        assertionFailure("Subclasses must implement finishAddMember")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .bgColorPage
        navigationItem.title = pageTitle
        navigationItem.leftBarButtonItem = .init(
            image: .closeBlack24,
            style: .plain,
            target: self,
            action: #selector(closeButtonAction)
        )
        addKeyboardObserver()
    }

    @objc
    func closeButtonAction() {
        navigationController?.dismiss(animated: true)
    }

    // MARK: - Observer

    override func keyboardWillShow(notification: Notification) {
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

    override func keyboardWillHide(notification: Notification) {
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
            if let nx_navigationBar {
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

    lazy var memberView: ChatAddMemberContactListView = {
        let config = ChatAddMemberContactListView.Configuration(
            mode: contactListMode,
            fromPubkey: memberFromPubkey,
            chatId: chatId
        )
        let view = ChatAddMemberContactListView(config: config)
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
        let config = ChatMemberSearchView.Configuration(mode: searchMode, chatId: chatId)
        let view = ChatMemberSearchView(config: config)
        view.delegate = self
        view.isHidden = true
        return view
    }()

    func beginSearch() {
        memberView.showIndicator(show: false)
        searchBar.refreshTextFieldStyle()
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
                make.bottom.equalTo(self.bottomBackView.snp.top)
                make.top.equalToSuperview().offset(SAFE_AREA_INSETS.top)
            }
            self.searchBar.alpha = 1.0
            self.searchView.isHidden = false
            self.view.layoutIfNeeded()
        } completion: { _ in
            self.searchBar.refreshTextFieldStyle()
        }
    }

    func endSearch() {
        memberView.showIndicator(show: true)
        searchBar.refreshTextFieldStyle()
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
                make.bottom.equalTo(self.bottomBackView.snp.top)
                if let nx_navigationBar = self.nx_navigationBar {
                    make.top.equalTo(nx_navigationBar.snp.bottom)
                }
            }
            self.searchBar.alpha = 0.0
            self.searchView.isHidden = true
            self.view.layoutIfNeeded()
        } completion: { _ in
            self.searchBar.refreshTextFieldStyle()
            self.searchBar.isHidden = true
        }
    }

    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorPage
    }
}
