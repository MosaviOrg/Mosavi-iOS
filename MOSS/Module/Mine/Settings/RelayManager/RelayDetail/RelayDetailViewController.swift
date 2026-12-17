//
//  RelayDetailViewController.swift
//  MOSS
//

import MossClientUI
import MossClientCore
import MossClientDB
import MossClientRelay
import UIKit
import SnapKit
import MossKit
import MossNostrKit

class RelayDetailViewController: BaseViewController {

    typealias RelayDeleteBlock = ((URL) -> Void)
    var relayDeleteBlock: RelayDeleteBlock?

    let relayURL: URL
    let relayInfo: RelayInfo?
    var sectionTypes: [RelayDetailSectionType] = []
    var sectionCellMap: [RelayDetailSectionType: [RelayDetailCellType]] = [:]

    // MARK: Init
    init(relayInfo: RelayInfo?, relayURL: URL) {
        self.relayURL = relayURL
        self.relayInfo = relayInfo
        super.init(nibName: nil, bundle: nil)
        buildSectionCellMap()
        requestUserMetadata()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func buildSectionCellMap() {
        guard let relayInfo else {
            setupEmptyView()
            return
        }

        sectionCellMap = [:]

        addProfileSection()
        addContactSection(from: relayInfo)
        addSingleSections(from: relayInfo)
        addTagsSection(from: relayInfo)
    }

    /// Shows the empty view
    private func setupEmptyView() {
        self.view.addEmptyView(emptyImage: .defaultData, emptyText: "relays_detail_not_exist".localized)
        self.tableView.isHidden = true
    }

    /// Adds the Profile Section
    private func addProfileSection() {
        sectionTypes.append(.profile)
        sectionCellMap[.profile] = [.profile, .relayUrl]
    }

    /// Adds the Contact Section
    private func addContactSection(from relayInfo: RelayInfo) {
        var cellTypes: [RelayDetailCellType] = []
        if relayInfo.contact != nil { cellTypes.append(.contact) }
        if relayInfo.description != nil { cellTypes.append(.description) }
        if relayInfo.paymentsUrl != nil { cellTypes.append(.paymentsUrl) }
        if relayInfo.software != nil { cellTypes.append(.software) }

        guard !cellTypes.isEmpty else { return }
        sectionTypes.append(.contact)
        sectionCellMap[.contact] = cellTypes
    }

    /// Adds single-item sections (e.g. Version, SupportedNips, Limitation)
    private func addSingleSections(from relayInfo: RelayInfo) {
        if relayInfo.version != nil {
            sectionTypes.append(.version)
            sectionCellMap[.version] = [.version]
        }
        if relayInfo.supportedNips != nil {
            sectionTypes.append(.supportedNips)
            sectionCellMap[.supportedNips] = [.supportedNips]
        }
        if relayInfo.limitation != nil {
            sectionTypes.append(.limitation)
            sectionCellMap[.limitation] = [.limitation]
        }
    }

    /// Adds the Tags Section
    private func addTagsSection(from relayInfo: RelayInfo) {
        var cellTypes: [RelayDetailCellType] = []
        if relayInfo.tags != nil { cellTypes.append(.tags) }
        if relayInfo.postingPolicy != nil { cellTypes.append(.postingPolicy) }

        guard !cellTypes.isEmpty else { return }
        sectionTypes.append(.tags)
        sectionCellMap[.tags] = cellTypes
    }

    var userEntity: UserMetadataEntity?
    var getProfile: GetProfile?
    private func requestUserMetadata() {
        guard let pubkey = relayInfo?.pubkey else {
            return
        }
        // Get history user entity from database
        userEntity = UserMetadataOpr.shared.find(pubkey: pubkey)
        tableView.reloadData()
        // Get new user metadata from relay
        getProfile = GetProfile()
        getProfile?.search(pubkey: pubkey, completion: { [weak self] result in
            guard let self else { return }
            DispatchQueue.asyncMain {
                self.getProfile = nil
                switch result {
                case .success(let entity):
                    self.userEntity = entity
                    self.tableView.reloadData()
                case .failure(let error):
                    MSLogger.error("requestUserMetadata error: \(error)", category: .relay)
                }
            }
        })
    }

    // MARK: UI
    override func viewDidLoad() {
        super.viewDidLoad()

        navigationItem.title = "settings_relays_title".localized
        view.backgroundColor = .bgColorPage
   }

    override func setupSubviews() {
        view.addSubview(tableView)
        navigationItem.setRightBarButton(UIBarButtonItem(customView: deleteButton), animated: false)
    }

    override func buildConstaints() {
        tableView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        deleteButton.titleLabel?.snp.makeConstraints({ make in
            make.horizontalEdges.equalToSuperview().inset(8)
            make.verticalEdges.equalToSuperview().inset(3)
            make.height.equalTo(24)
        })
    }

    @objc private func deleteButtonAction() {
        var config = MSSheetConfiguration.default()
        config.messageText = "relays_delete_desc".localized
        config.redButtonText = "relays_detail_delete".localized
        config.redButtonAction = { [weak self] in
            guard let self else { return }
            self.relayDeleteBlock?(self.relayURL)
            self.navigationController?.popViewController(animated: true)
        }
        MSSheet.showSheet(config: config)
    }

    // MARK: TableView
    internal let separatorCellIdentifier = "RelayDetailTableView_SeparatorCell"
    lazy var tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .plain)
        tableView.backgroundColor = .clear
        tableView.delegate = self
        tableView.dataSource = self
        tableView.separatorStyle = .none
        tableView.sectionHeaderHeight = 0.0
        RelayDetailCellType.allCases.forEach { type in
            tableView.register(type.cellClass, forCellReuseIdentifier: type.cellIdentifier)
        }
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: separatorCellIdentifier)
        return tableView
    }()
    lazy var deleteButton: CustomButton = {
        let button = CustomButton()
        button.titleFont = .pingFangSemibold(ofSize: .titleMedium)
        button.titleColor = .white100
        button.titleText = "relays_detail_delete".localized
        button.backgroundColor = .error6
        button.layer.cornerRadius = 4
        button.addTarget(self, action: #selector(deleteButtonAction), for: .touchUpInside)
        button.sizeToFit()
        return button
    }()
}

extension RelayDetailViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorPage
    }

    override var nx_shadowColor: UIColor? {
        return .bgColorSecondarycontainerActive
    }
}
