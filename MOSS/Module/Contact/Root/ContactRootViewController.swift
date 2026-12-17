//
//  ContactRootViewController.swift
//  MOSS
//

import MossClientUI
import UIKit
import NXNavigationExtension
import SnapKit
import CYLTabBarController
import MossKit

class ContactRootViewController: BaseViewController {

    var manager: ContactManager?
    init() {
        super.init(nibName: nil, bundle: nil)
        if let keyPair = AccountServiceInstance()?.keyPair {
            manager = ContactManager(keyPair: keyPair)
            manager?.vc = self
        }
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .bgColorPage
        navigationItem.title = "contacts_title".localized
        addObservers()
    }

    // MARK: Observer
    private func addObservers() {
        NotificationCenter.default.addObserver(self, selector: #selector(newFriendsDidUpdated(_:)), name: .newFriendsDidUpdated, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(groupNotificationDidChanged(_:)), name: .groupNotificationDidChanged, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(channelNotificationDidChanged(_:)), name: .channelNotificationDidChanged, object: nil)
    }

    @objc private func newFriendsDidUpdated(_ notification: Notification) {
        DispatchQueue.asyncMain { [weak self] in
            guard let self else { return }
            self.reloadData()
        }
    }

    @objc private func groupNotificationDidChanged(_ notification: Notification) {
        DispatchQueue.asyncMain { [weak self] in
            guard let self else { return }
            self.reloadData()
        }
    }

    @objc private func channelNotificationDidChanged(_ notification: Notification) {
        DispatchQueue.asyncMain { [weak self] in
            guard let self else { return }
            self.reloadData()
        }
    }

    // MARK: Public
    public func reloadData() {
        navigationItem.title = "contacts_title".localized
        tableView.reloadData()
    }

    // MARK: Action
    @objc private func addButtonAction() {
        ContactServiceInstance()?.pushContactAdd()
    }

    // MARK: UI
    override func setupSubviews() {
        navigationItem.setRightBarButton(UIBarButtonItem(customView: addButton), animated: false)
        view.addSubview(tableView)
    }

    override func buildConstaints() {
        tableView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(SAFE_AREA_INSETS.top)
            make.left.right.equalToSuperview()
            make.bottom.equalToSuperview()
        }
    }

    lazy var tableView: ContactTabTableView = {
        let tableView = ContactTabTableView()
        tableView.manager = manager
        return tableView
    }()

    lazy var addButton: CustomButton = {
        let button = CustomButton()
        button.image = .contactNavigationAdd
        button.sizeToFit()
        button.addTarget(self, action: #selector(addButtonAction), for: .touchUpInside)
        return button
    }()
}

extension ContactRootViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorPage
    }
}
