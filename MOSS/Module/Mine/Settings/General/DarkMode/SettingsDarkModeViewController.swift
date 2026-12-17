//
//  SettingsDarkModeViewController.swift
//  MOSS
//

import MossClientUI
import UIKit
import NXNavigationExtension
import SnapKit

class SettingsDarkModeViewController: BaseViewController {

    var enableAutomatic: Bool = true
    var enableDark: Bool = false
    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .bgColorPage
        navigationItem.title = "settings_dark_mode_title".localized
        enableAutomatic = SettingsServiceInstance.darkModeEnableFollowSystem
        enableDark = SettingsServiceInstance.darkModeEnableDark
        updateTableView()
    }

    override func setupSubviews() {
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    private func updateTableView() {
        if let lightCell = tableView.cellForRow(at: .init(row: 0, section: 1)) as? DarkModeSelectCell {
            lightCell.rightImageView.isHidden = enableDark
        }
        if let darkCell = tableView.cellForRow(at: .init(row: 1, section: 1)) as? DarkModeSelectCell {
            darkCell.rightImageView.isHidden = !enableDark
        }
        tableView.reloadData()
    }
    
    private func updateDarkMode() {
        SettingsServiceInstance.updateDarkMode(followSystem: enableAutomatic, enableDark: enableDark)
    }
    
    // MARK: Action
    @objc private func switchDidChanged(sender: UISwitch) {
        enableAutomatic = sender.isOn
        updateTableView()
        updateDarkMode()
    }
    
    private func darkModeDidChanged(with indexPath: IndexPath) {
        if indexPath.row == 0 {
            enableDark = false
        } else if indexPath.row == 1 {
            enableDark = true
        }
        updateTableView()
        updateDarkMode()
    }
    
    // MARK: TableView
    private let headerIdentifier = "\(SettingsDarkModeViewController.self)_header"
    lazy var tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .plain)
        tableView.backgroundColor = .clear
        tableView.delegate = self
        tableView.dataSource = self
        tableView.separatorStyle = .none
        tableView.register(DarkModeSwitchCell.self, forCellReuseIdentifier: DarkModeSwitchCell.cellIdentifier)
        tableView.register(DarkModeSelectCell.self, forCellReuseIdentifier: DarkModeSelectCell.cellIdentifier)
        tableView.register(UITableViewHeaderFooterView.self, forHeaderFooterViewReuseIdentifier: headerIdentifier)

        return tableView
    }()
}

// MARK: - TableView
extension SettingsDarkModeViewController: UITableViewDataSource, UITableViewDelegate {
    func numberOfSections(in tableView: UITableView) -> Int {
        return enableAutomatic ? 1 : 2
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 {
            return 1
        } else if section == 1 {
            return 2
        }
        return 0
    }
    
    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        return 8.0
    }
    
    func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? {
        return tableView.dequeueReusableHeaderFooterView(withIdentifier: headerIdentifier)
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return SettingsBaseUI.baseCellHeight
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            if let cell = tableView.dequeueReusableCell(withIdentifier: DarkModeSwitchCell.cellIdentifier) as? DarkModeSwitchCell {
                cell.modeSwitch.isOn = enableAutomatic
                cell.modeSwitch.addTarget(self, action: #selector(switchDidChanged(sender:)), for: .valueChanged)
                return cell
            }
        } else if indexPath.section == 1 {
            if let cell = tableView.dequeueReusableCell(withIdentifier: DarkModeSelectCell.cellIdentifier, for: indexPath) as? DarkModeSelectCell {
                cell.type = DarkModeSelectCell.CellType(rawValue: indexPath.row) ?? .Light
                if indexPath.row == 0 {
                    cell.rightImageView.isHidden = enableDark
                } else if indexPath.row == 1 {
                    cell.rightImageView.isHidden = !enableDark
                }
                return cell
            }
        }
        return UITableViewCell()
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if indexPath.section == 1 {
            darkModeDidChanged(with: indexPath)
        }
    }
}

extension SettingsDarkModeViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorPage
    }
    override var nx_shadowColor: UIColor? {
        return .bgColorSecondarycontainerActive
    }
}
