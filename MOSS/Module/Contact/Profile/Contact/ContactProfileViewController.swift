//
//  ContactProfileViewController.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import UIKit
import SnapKit
import MossKit

class ContactProfileViewController: BaseViewController {

    let pubkey: String
    var userEntity: UserMetadataEntity?
    var isSelf: Bool {
        return AccountServiceInstance()?.loginPubkey == pubkey
    }

    // MARK: Init

    /// Init profile VC
    /// - Parameter userEntity: ``UserMetadataEntity``
    init(with userEntity: UserMetadataEntity) {
        self.pubkey = userEntity.pubkey
        self.userEntity = userEntity
        super.init(nibName: nil, bundle: nil)
    }

    /// Init profile vc with pubkey hex string.
    /// - Maybe return nil
    /// - Parameter pubkeyHex: Public key Hex string
    init(with pubkeyHex: String) {
        self.pubkey = pubkeyHex
        // Find entity in database
        if let entity = UserMetadataOpr.shared.find(pubkey: pubkeyHex) {
            self.userEntity = entity
        }
        super.init(nibName: nil, bundle: nil)
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    private init() {
        fatalError("init() has not been implemented")
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .bgColorPage
        reloadData()
        setupBackView()
        addObserver()
        updateRelationship()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        headerBackView.width = tableView.width
    }

    // MARK: - Data

    var cellData: [ContactProfileCellType] = []

    // The Apply info between current user with userEntity
    var applyEntity: ContactApplyEntity?
    // The Contact info between current user with userEntity
    var contactEntity: ContactEntity?
    // The Relationship between current user with userEntity
    var relationshipEntity: ContactRelationshipEntity?

    var momentsMediaItemList: [MomentsPostMediaItem] = []

    func reloadData() {
        applyEntity = ContactRelationshipOpr.shared.findApplyEntity(to: pubkey)
        contactEntity = ContactOpr.shared.find(pubkey: pubkey)
        relationshipEntity = ContactRelationshipOpr.shared.findRelationShip(to: pubkey)
        DispatchQueue.asyncMain { [weak self] in
            self?.buildCellData()
            self?.tableView.reloadData()
        }
        fetchMomentsPriview()
    }

    // MARK: - UI

    override func setupSubviews() {
        if !isSelf {
            navigationItem.setRightBarButton(UIBarButtonItem(customView: moreButton), animated: false)
        }
        view.addSubview(tableView)
    }

    override func buildConstaints() {
        guard let nx_navigationBar else { return }
        tableView.snp.makeConstraints { make in
            make.top.equalTo(nx_navigationBar.snp.bottom)
            make.left.bottom.right.equalToSuperview()
        }
    }

    var headerBackView = UIView()
    private func setupBackView() {
        headerBackView.backgroundColor = .bgColorContainer
        tableView.addSubview(headerBackView)
    }

    lazy var moreButton: CustomButton = {
        let button = CustomButton()
        button.image = .moreBlack24
        button.addTarget(self, action: #selector(moreButtonAction), for: .touchUpInside)
        return button
    }()

    lazy var tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .plain)
        tableView.backgroundColor = .clear
        tableView.delegate = self
        tableView.dataSource = self
        tableView.separatorStyle = .none
        ContactProfileCellType.allCases.forEach { type in
            tableView.register(type.cellClass, forCellReuseIdentifier: type.cellIdentifier)
        }
        return tableView
    }()
}

extension ContactProfileViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorContainer
    }
}
