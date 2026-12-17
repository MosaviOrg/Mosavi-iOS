//
//  SettingsPrivacyViewController.swift
//  MOSS
//

import MossClientUI
import UIKit
import SnapKit
import NXNavigationExtension

class SettingsPrivacyViewController: BaseViewController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .bgColorPage
        navigationItem.title = "settings_privacy".localized
    }

    override func setupSubviews() {
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    // MARK: TableView
    private var cellTypes: [SettingsCellType] {
        return [.blockList, .channelPrivacySettings]
    }

    private let cellIdentifier = SettingsCell.self.description()
    lazy var tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .plain)
        tableView.backgroundColor = .clear
        tableView.delegate = self
        tableView.dataSource = self
        tableView.separatorStyle = .none
        tableView.register(SettingsCell.self, forCellReuseIdentifier: cellIdentifier)
        return tableView
    }()
}

extension SettingsPrivacyViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return cellTypes.count
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return SettingsBaseUI.baseCellHeight
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: cellIdentifier, for: indexPath)
        let type = cellTypes[indexPath.row]
        if let settingsCell = cell as? SettingsCell {
            settingsCell.cellType = type
        }
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let type = cellTypes[indexPath.row]
        didSelectCell(type: type)
    }

    func didSelectCell(type: SettingsCellType) {
        switch type {
        case .blockList:
            enterBlockList()
        case .channelPrivacySettings:
            enterChannelPrivacySettings()
        default:
            break
        }
    }
}

extension SettingsPrivacyViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorPage
    }
    override var nx_shadowColor: UIColor? {
        return .bgColorSecondarycontainerActive
    }
}
