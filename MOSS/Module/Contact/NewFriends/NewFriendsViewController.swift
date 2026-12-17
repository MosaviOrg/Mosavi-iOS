//
//  NewFriendsViewController.swift
//  MOSS
//

import MossClientUI
import UIKit
import SnapKit
import MossKit

/// New Friends Page
class NewFriendsViewController: BaseViewController {

    override func viewDidLoad() {
        super.viewDidLoad()

        navigationItem.title = "new_friends_title".localized
        view.backgroundColor = .bgColorPage
    }

    var deinitBlock: (() -> Void)?
    deinit {
        deinitBlock?()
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
        guard let nx_navigationBar else { return }
        tableView.snp.makeConstraints { make in
            make.top.equalTo(nx_navigationBar.snp.bottom)
            make.left.right.equalToSuperview()
            make.bottom.equalToSuperview()
        }
    }

    lazy var tableView: NewFriendsTableView = {
        return NewFriendsTableView()
    }()

    lazy var addButton: CustomButton = {
        let button = CustomButton()
        button.image = .contactNavigationAdd
        button.sizeToFit()
        button.addTarget(self, action: #selector(addButtonAction), for: .touchUpInside)
        return button
    }()
}

extension NewFriendsViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorPage
    }
}
