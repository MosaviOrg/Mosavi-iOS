//
//  SettingsRelayViewController.swift
//  MOSS
//

import MossClientUI
import UIKit
import NXNavigationExtension
import SnapKit

class SettingsRelayViewController: BaseViewController {

    var viewModel = SettingsRelayViewModel()
    
    // MARK: Init
    override init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: Bundle?) {
        super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil)
        viewModel.relayVC = self
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: UI
    override func viewDidLoad() {
        super.viewDidLoad()

        navigationItem.title = "settings_relays_title".localized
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
    
    // MARK: TableView
    private let footerIdentifier = "\(SettingsRelayViewController.self)_footer"
    lazy var tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .plain)
        tableView.backgroundColor = .clear
        tableView.delegate = self
        tableView.dataSource = self
        tableView.separatorStyle = .none
        tableView.sectionHeaderHeight = 0.0
        SettingsRelayCellType.allCases.forEach { type in
            tableView.register(type.cellClass, forCellReuseIdentifier: type.cellIdentifier)
        }
        tableView.register(UITableViewHeaderFooterView.self, forHeaderFooterViewReuseIdentifier: footerIdentifier)
        return tableView
    }()
}

// MARK: - UITableView
extension SettingsRelayViewController: UITableViewDataSource, UITableViewDelegate {
    func numberOfSections(in tableView: UITableView) -> Int {
        return viewModel.numberOfSections()
    }
    
    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        return 8.0
    }
    
    func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? {
        return tableView.dequeueReusableHeaderFooterView(withIdentifier: footerIdentifier)
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.numberOfRows(for: section)
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if let cellType = viewModel.cellType(for: indexPath) {
            return cellType.cellHeight
        }
        return 0.0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if let cellType = viewModel.cellType(for: indexPath) {
            let cell = tableView.dequeueReusableCell(withIdentifier: cellType.cellIdentifier, for: indexPath)
            cell.contentView.backgroundColor = .bgColorContainer
            cell.selectionStyle = .none
            if let titleCell = cell as? SettingsRelayTitleCell {
                titleCell.usingState = indexPath.section == 1 ? .using : .unused
            }
            if let infoCell = cell as? SettingsRelayInfoCell {
                let relayInfo = viewModel.cellRelayInfo(for: indexPath)
                infoCell.relayInfo = relayInfo
                infoCell.usingStateActionBlock = { [weak self] relayInfo in
                    guard let self else { return }
                    self.relayUsingStateAction(relayInfo: relayInfo)
                }
            }
            if let infoSeparator = cell as? SettingsRelayInfoSeparatorCell {
                infoSeparator.cellType = cellType
            }
            return cell
        }
        return UITableViewCell()
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if let cellType = viewModel.cellType(for: indexPath) {
            if cellType == .add {
                viewModel.enterRelayAddPage()
            } else if cellType == .info {
                if let relayInfo = viewModel.cellRelayInfo(for: indexPath) {
                    viewModel.enterRelayDetailPage(relayInfo: relayInfo)
                }
            }
        }
    }
    
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        if let relayInfo = viewModel.cellRelayInfo(for: indexPath) {
            viewModel.testRelaySpeed(relayInfo: relayInfo)
        }
    }
}

extension SettingsRelayViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorPage
    }
    override var nx_shadowColor: UIColor? {
        return .bgColorSecondarycontainerActive
    }
}
