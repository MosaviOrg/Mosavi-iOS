//
//  TeamProfileViewController.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import SnapKit
import MossKit

class TeamProfileViewController: BaseViewController {

    let teamID: String
    var teamEntity: ServerMetadataEntity?

    // MARK: - Life Cycle

    init(teamID: String) {
        self.teamID = teamID
        self.teamEntity = ServerMetadataOpr.shared.find(id: teamID, lang: SettingsServiceInstance.appLanguage)
        super.init(nibName: nil, bundle: nil)
    }

    init(teamEntity: ServerMetadataEntity) {
        self.teamID = teamEntity.id
        self.teamEntity = teamEntity
        super.init(nibName: nil, bundle: nil)
    }

    private init() {
        fatalError("init() has not been implemented")
    }

    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .bgColorPage
        reloadData()
        setupHeaderBackView()
        updateTeamEntity()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        headerBackView.width = tableView.width
    }

    // MARK: - Data

    var cellData: [TeamProfileCellType] = []

    private func updateTeamEntity() {
        guard let keyPair = AccountServiceInstance()?.keyPair else {
            return
        }
        Task {
            let teamService = TeamService(keyPair: keyPair)
            let lng = SettingsServiceInstance.appLanguage
            if let entities = try? await teamService.updateTeamInfo(),
               let teamEntity = entities.first(where: { $0.lang == lng }) {
                self.teamEntity = teamEntity
                self.reloadData()
            }
        }
    }

    private func reloadData() {
        DispatchQueue.asyncMain { [weak self] in
            self?.buildCellData()
            self?.tableView.reloadData()
        }
    }

    private func buildCellData() {
        var _cellData: [TeamProfileCellType] = []
        _cellData.append(contentsOf: [.info, .about, .separator, .message])
        self.cellData = _cellData
    }

    // MARK: - UI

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
        tableView.separatorStyle = .none
        tableView.delegate = self
        tableView.dataSource = self
        TeamProfileCellType.allCases.forEach {
            tableView.register($0.cellClass, forCellReuseIdentifier: $0.cellIdentifier)
        }
        return tableView
    }()

    var headerBackView = UIView()
    private func setupHeaderBackView() {
        headerBackView.backgroundColor = .bgColorContainer
        tableView.addSubview(headerBackView)
    }
}

extension TeamProfileViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorContainer
    }
}
