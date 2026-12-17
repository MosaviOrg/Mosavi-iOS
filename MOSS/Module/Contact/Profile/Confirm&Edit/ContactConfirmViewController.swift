//
//  ContactConfirmViewController.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import UIKit
import SnapKit
import CombineCocoa
import Combine
import MossKit

class ContactConfirmViewController: BaseViewController {

    let pubkey: String
    let userEntity: UserMetadataEntity?
    init(pubkey: String) {
        self.pubkey = pubkey
        self.userEntity = UserMetadataOpr.shared.find(pubkey: pubkey)
        super.init(nibName: nil, bundle: nil)
    }

    init(userEntity: UserMetadataEntity) {
        self.pubkey = userEntity.pubkey
        self.userEntity = userEntity
        super.init(nibName: nil, bundle: nil)
    }

    private init() {
        fatalError("init() has not been implemented")
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    var aliasTextField: UITextField?
    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .bgColorContainer
    }

    // MARK: UI
    override func setupSubviews() {
        view.addSubview(navigationBar)
        view.addSubview(tableView)
    }
    
    override func buildConstaints() {
        navigationBar.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalToSuperview().offset(SAFE_AREA_INSETS.top)
            make.height.equalTo(NAVI_BAR_HEIGHT)
        }
        tableView.snp.makeConstraints { make in
            make.top.equalTo(navigationBar.snp.bottom)
            make.left.bottom.right.equalToSuperview()
        }
    }

    lazy var navigationBar: NavigationBar = {
        let bar = NavigationBar()
        bar.title = "confirm_request_title".localized
        bar.cancelButton.addActionBlock { [weak self] _ in
            self?.dismiss(animated: true)
        }
        bar.doneButton.addTarget(self, action: #selector(confirmButtonAction), for: .touchUpInside)
        return bar
    }()
    lazy var tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .plain)
        tableView.backgroundColor = .clear
        tableView.delegate = self
        tableView.dataSource = self
        tableView.separatorStyle = .none
        ContactConfirmCellType.allCases.forEach { type in
            tableView.register(type.cellClass, forCellReuseIdentifier: type.cellIdentifier)
        }
        return tableView
    }()
}

extension ContactConfirmViewController: UITableViewDataSource, UITableViewDelegate {
    
    var cellTypes: [ContactConfirmCellType] {
        return [
            .aliasTitle,
            .alias
        ]
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return cellTypes.count
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let cellType = cellTypes[indexPath.row]
        return cellType.cellHeight
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cellType = cellTypes[indexPath.row]
        let cell = tableView.dequeueReusableCell(withIdentifier: cellType.cellIdentifier, for: indexPath)
        if let titleCell = cell as? ContactConfirmTitleCell {
            titleCell.cellType = cellType
        }
        if let aliasCell = cell as? ContactConfirmAliasCell {
            aliasCell.alias = userEntity?.alias
            aliasTextField = aliasCell.textField
        }
        return cell
    }
    
}
