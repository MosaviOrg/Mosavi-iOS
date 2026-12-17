//
//  SettingsNotificationViewController.swift
//  MOSS
//

import MossClientUI
import Foundation
import NXNavigationExtension
import SnapKit

class SettingsNotificationViewController: BaseViewController {

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .bgColorPage
        navigationItem.title = "settings_notification".localized
        refreshData()
        addObserver()
    }

    override func setupSubviews() {
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    private var isOn: Bool = false
    @objc private func refreshData() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.asyncMain {
                self.isOn = settings.authorizationStatus == .authorized
                self.tableView.reloadData()
            }
        }
    }

    // MARK: Observe
    private func addObserver() {
        NotificationCenter.default.addObserver(self, selector: #selector(refreshData), name: UIApplication.willEnterForegroundNotification, object: nil)
    }

    // MARK: TableView
    private var cellTypes: [SettingsNotificationCellType] {
        if isOn {
            return [.header, .systemNotification, .showPreviewText]
        } else {
            return [.header, .systemNotification, .footer]
        }
    }

    lazy var tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .plain)
        tableView.backgroundColor = .clear
        tableView.delegate = self
        tableView.dataSource = self
        tableView.separatorStyle = .none
        tableView.register(SettingsNotificationCell.self, forCellReuseIdentifier: SettingsNotificationCell.cellIdentifier)
        return tableView
    }()
}

extension SettingsNotificationViewController: SettingsNotificationCellDelegate {
    func cellSwitchDidChanged(cell: SettingsNotificationCell, isOn: Bool) {
        var notificationSettings = SettingsServiceInstance.notificationSettings
        if cell.cellType == .showPreviewText {
            notificationSettings.enableShowPreviewText = isOn
        }
        SettingsServiceInstance.notificationSettings = notificationSettings
    }
}

extension SettingsNotificationViewController: UITableViewDataSource, UITableViewDelegate {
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
        if let notificationCell = cell as? SettingsNotificationCell {
            notificationCell.delegate = self
            notificationCell.isOn = isOn
            notificationCell.cellType = cellType
            if cellType == .showPreviewText {
                let notificationSettings = SettingsServiceInstance.notificationSettings
                notificationCell.isSwitchOn = notificationSettings.enableShowPreviewText
            }
            notificationCell.updateUI()
        }
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let cellType = cellTypes[indexPath.row]
        if cellType == .systemNotification {
            UIApplication.openSettingsURL()
        }
    }
}

extension SettingsNotificationViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorPage
    }

    override var nx_shadowColor: UIColor? {
        return .bgColorSecondarycontainerActive
    }
}
