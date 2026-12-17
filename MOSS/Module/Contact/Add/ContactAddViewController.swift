//
//  ContactAddViewController.swift
//  MOSS
//

import MossClientUI
import UIKit
import SnapKit

class ContactAddViewController: BaseViewController {

    override func viewDidLoad() {
        super.viewDidLoad()

        navigationItem.title = "add_contacts_title".localized
        view.backgroundColor = .bgColorPage
    }

    override func setupSubviews() {
        view.addSubview(tableView)
    }

    override func buildConstaints() {
        tableView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    lazy var tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .plain)
        tableView.backgroundColor = .clear
        tableView.delegate = self
        tableView.dataSource = self
        tableView.separatorStyle = .none
        tableView.sectionHeaderHeight = 0.0
        ContactAddCellType.allCases.forEach { type in
            tableView.register(type.cellClass, forCellReuseIdentifier: type.cellIdentifier)
        }
        return tableView
    }()
}

extension ContactAddViewController: UITableViewDataSource, UITableViewDelegate {
    var cellTypes: [ContactAddCellType] {
        return [
            .search,
            .pubkey,
            .scanQRCode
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
        if let functionCell = cell as? ContactAddFunctionCell {
            functionCell.cellType = cellType
        }
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let cellType = cellTypes[indexPath.row]
        if cellType == .scanQRCode {
            let config = QRCodeScanConfiguration(scene: .chat)
            QRCodeServiceInstance()?.showQRCodeScan(config: config)
        }
    }
}

extension ContactAddViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorPage
    }
}
