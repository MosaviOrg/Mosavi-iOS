//
//  ProfileSettingsViewController.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import UIKit
import SnapKit

class ProfileSettingsViewController: BaseViewController {

    let pubkey: String
    init(pubkey: String) {
        self.pubkey = pubkey
        super.init(nibName: nil, bundle: nil)
    }

    private init() {
        fatalError("init() has not been implemented")
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .bgColorPage
        navigationItem.title = "profile_settings_title".localized
        refreshContact()
        addObserver()
    }

    // MARK: Data
    var userEntity: UserMetadataEntity?
    var contact: ContactEntity?
    var relationship: ContactRelationshipEntity?
    var cellTypes: [ProfileSettingsCellType] = []
    func refreshContact() {
        let pubkey = self.pubkey
        userEntity = UserMetadataOpr.shared.find(pubkey: pubkey)
        contact = ContactOpr.shared.find(pubkey: pubkey)
        relationship = ContactRelationshipOpr.shared.findRelationShip(to: pubkey)
        var _cellTypes: [ProfileSettingsCellType] = []
        _cellTypes.append(.editContact)
        _cellTypes.append(.separator)
//        if contact != nil {
//            _cellTypes.append(.shareContact)
//            _cellTypes.append(.separator)
//        }
        _cellTypes.append(.block)
//        _cellTypes.append(.report)
        if contact != nil {
            _cellTypes.append(.separator)
            _cellTypes.append(.delete)
        }
        cellTypes = _cellTypes
        tableView.reloadData()
    }

    // MARK: Observer
    private func addObserver() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(userMetadataEntityDidUpserted(_:)),
            name: .UserMetadataEntityDidUpserted,
            object: nil
        )
    }

    @objc private func userMetadataEntityDidUpserted(_ notification: Notification) {
        guard let updatedPubkey = notification.object as? String,
              updatedPubkey == pubkey else {
            return
        }
        DispatchQueue.asyncMain { [weak self] in
            self?.refreshContact()
        }
    }

    // MARK: UI
    override func setupSubviews() {
        view.addSubview(tableView)
    }

    override func buildConstaints() {
        guard let nx_navigationBar else { return }
        tableView.snp.makeConstraints { make in
            make.top.equalTo(nx_navigationBar.snp.bottom)
            make.left.bottom.right.equalToSuperview()
        }
    }

    lazy var tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .plain)
        tableView.backgroundColor = .clear
        tableView.delegate = self
        tableView.dataSource = self
        tableView.separatorStyle = .none
        ProfileSettingsCellType.allCases.forEach { type in
            tableView.register(type.cellClass, forCellReuseIdentifier: type.cellIdentifier)
        }
        return tableView
    }()
}

extension ProfileSettingsViewController: UITableViewDataSource, UITableViewDelegate {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        cellTypes.count
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let cellType = cellTypes[indexPath.row]
        return cellType.cellHeight
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cellType = cellTypes[indexPath.row]
        let cell = tableView.dequeueReusableCell(withIdentifier: cellType.cellIdentifier, for: indexPath)
        if let baseCell = cell as? ProfileSettingsBaseCell {
            baseCell.cellType = cellType
        } else {
            cell.contentView.backgroundColor = .bgColorPage
        }
        if let switchCell = cell as? ProfileSettingsSwitchCell {
            if cellType == .block {
                switchCell.switchButton.isOn = relationship?.blocked ?? false
            }
            switchCell.switchActionBlock = { [weak self] isOn in
                if cellType == .block {
                    self?.blockAction(isOn: isOn)
                }
            }
        }
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let cellType = cellTypes[indexPath.row]
        switch cellType {
        case .editContact:
            enterEditPage()
        case .shareContact:
            enterSharePage()
        case .report:
            enterReportPage()
        case .delete:
            deleteAction()
        default:
            break
        }
    }

}

extension ProfileSettingsViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorPage
    }
}
