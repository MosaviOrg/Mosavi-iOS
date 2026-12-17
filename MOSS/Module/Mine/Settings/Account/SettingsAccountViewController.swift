//
//  SettingsAccountViewController.swift
//  MOSS
//

import MossClientUI
import UIKit
import SnapKit
import NXNavigationExtension

class SettingsAccountViewController: BaseViewController {

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .bgColorPage
        navigationItem.title = "settings_account_title".localized
    }

    override func setupSubviews() {
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    // MARK: TableView
    private let cellIdentifier = SettingsCell.self.description()
    private let headerIdentifier = SettingsAccountHeader.self.description()
    lazy var tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .grouped)
        tableView.backgroundColor = .clear
        tableView.delegate = self
        tableView.dataSource = self
        tableView.separatorStyle = .none
        tableView.sectionHeaderHeight = UITableView.automaticDimension
        tableView.register(SettingsCell.self, forCellReuseIdentifier: cellIdentifier)
        tableView.register(SettingsAccountHeader.self, forHeaderFooterViewReuseIdentifier: headerIdentifier)
        return tableView
    }()
}

extension SettingsAccountViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 1
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return SettingsBaseUI.baseCellHeight
    }

    func tableView(_ tableView: UITableView, estimatedHeightForHeaderInSection section: Int) -> CGFloat {
        return 170
    }

    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        return tableView.dequeueReusableHeaderFooterView(withIdentifier: headerIdentifier)
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: cellIdentifier, for: indexPath)
        let type: SettingsCellType = .deleteAccount
        if let settingsCell = cell as? SettingsCell {
            settingsCell.cellType = type
        }
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        showDeleteAccountSheet()
    }
}

extension SettingsAccountViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorPage
    }
    override var nx_shadowColor: UIColor? {
        return .bgColorSecondarycontainerActive
    }
}
