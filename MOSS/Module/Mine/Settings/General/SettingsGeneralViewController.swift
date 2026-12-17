//
//  SettingsGeneralViewController.swift
//  MOSS
//

import MossClientUI
import UIKit
import NXNavigationExtension
import SnapKit

class SettingsGeneralViewController: BaseViewController {

    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .bgColorPage
        navigationItem.title = "settings_general".localized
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
        NotificationCenter.default.addObserver(self, selector: #selector(reloadData), name: DarkModeDidChangedNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(reloadData), name: AppLanguageDidChangedNotification, object: nil)
    }
    
    @objc private func reloadData() {
        navigationItem.title = "settings_general".localized
        tableView.reloadData()
    }
    
    // MARK: TableView
    private var settingsGeneralCellTypes: [[SettingsCellType]] {
        return [
            [.language, .darkMode, .textSize]
        ]
    }
    
    private let cellIdentifier = SettingsCell.self.description()
    private let headerIdentifier = "\(SettingsGeneralViewController.self)_header"
    lazy var tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .plain)
        tableView.backgroundColor = .clear
        tableView.delegate = self
        tableView.dataSource = self
        tableView.separatorStyle = .none
        tableView.register(SettingsCell.self, forCellReuseIdentifier: cellIdentifier)
        tableView.register(UITableViewHeaderFooterView.self, forHeaderFooterViewReuseIdentifier: headerIdentifier)
        return tableView
    }()
}

extension SettingsGeneralViewController: UITableViewDelegate, UITableViewDataSource {
    func numberOfSections(in tableView: UITableView) -> Int {
        return settingsGeneralCellTypes.count
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        let cellTypes = settingsGeneralCellTypes[section]
        return cellTypes.count
    }
    
    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        return 0.0
    }
    
    func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? {
        return tableView.dequeueReusableHeaderFooterView(withIdentifier: headerIdentifier)
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return SettingsBaseUI.baseCellHeight
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: cellIdentifier, for: indexPath)
        let type = settingsGeneralCellTypes[indexPath.section][indexPath.row]
        if let settingsCell = cell as? SettingsCell {
            settingsCell.cellType = type
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let type = settingsGeneralCellTypes[indexPath.section][indexPath.row]
        didSelectCell(type: type)
    }
}

// MARK: - Action
extension SettingsGeneralViewController {
    func didSelectCell(type: SettingsCellType) {
        switch type {
        case .darkMode:
            let darkModeVC = SettingsDarkModeViewController()
            navigationController?.pushViewController(darkModeVC, animated: true)
        case .language:
            let languageVC = SettingsLanguageViewController()
            languageVC.modalPresentationStyle = .fullScreen
            self.present(languageVC, animated: true)
        case .textSize:
            let textSizeVC = SettingsTextSizeViewController()
            textSizeVC.modalPresentationStyle = .fullScreen
            self.present(textSizeVC, animated: true)
        default:
            break
        }
    }
}

extension SettingsGeneralViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorPage
    }
    override var nx_shadowColor: UIColor? {
        return .bgColorSecondarycontainerActive
    }
}
