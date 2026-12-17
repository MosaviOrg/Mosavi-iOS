//
//  SettingsViewController.swift
//  MOSS
//

import MossClientUI
import UIKit
import SnapKit

class SettingsViewController: BaseViewController {

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .bgColorPage
        navigationItem.title = "settings_preferences_menu".localized
        addObserver()
    }

    override func setupSubviews() {
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    // MARK: Observer
    private func addObserver() {
        NotificationCenter.default.addObserver(self, selector: #selector(reloadData), name: AppLanguageDidChangedNotification, object: nil)
    }

    @objc private func reloadData() {
        navigationItem.title = "settings_preferences_menu".localized
        tableView.reloadData()
    }

    // MARK: TableView
    private var settingsRootCellTypes: [[SettingsCellType]] {
        var cellTypes: [[SettingsCellType]] = []
        cellTypes.append([.account])
        cellTypes.append([.notification, .general, .privacy])
        cellTypes.append([.about])
        cellTypes.append([.switchAccount])
        cellTypes.append([.logout])
#if DEBUG
        cellTypes.append([.gitInfo])
#endif
        return cellTypes
    }

    private let headerIdentifier = "\(SettingsViewController.self)_header"
    lazy var tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .plain)
        tableView.backgroundColor = .clear
        tableView.delegate = self
        tableView.dataSource = self
        tableView.separatorStyle = .none
        SettingsCellType.allCases.forEach { cellType in
            tableView.register(cellType.cellClass, forCellReuseIdentifier: cellType.cellIdentifier)
        }
        tableView.register(UITableViewHeaderFooterView.self, forHeaderFooterViewReuseIdentifier: headerIdentifier)
        return tableView
    }()
}

extension SettingsViewController: UITableViewDelegate, UITableViewDataSource {

    func numberOfSections(in tableView: UITableView) -> Int {
        return settingsRootCellTypes.count
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        let cellTypes = settingsRootCellTypes[section]
        return cellTypes.count
    }

    func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? {
        let header = tableView.dequeueReusableHeaderFooterView(withIdentifier: headerIdentifier)
        return header
    }

    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        return 8.0
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let type = settingsRootCellTypes[indexPath.section][indexPath.row]
        if type == .gitInfo {
            return type.gitInfoHeight(width: tableView.width)
        }
        return SettingsBaseUI.baseCellHeight
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let type = settingsRootCellTypes[indexPath.section][indexPath.row]
        let cell = tableView.dequeueReusableCell(withIdentifier: type.cellIdentifier, for: indexPath)
        if let settingsCell = cell as? SettingsCell {
            settingsCell.cellType = type
        }
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let type = settingsRootCellTypes[indexPath.section][indexPath.row]
        didSelectCell(type: type)
    }
}

extension SettingsViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorPage
    }
    override var nx_shadowColor: UIColor? {
        return .bgColorSecondarycontainerActive
    }
}
