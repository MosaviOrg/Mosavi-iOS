//
//  ChannelChatManageViewController.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import Foundation
import NXNavigationExtension
import SnapKit

class ChannelChatManageViewController: BaseViewController {

    let channelId: String
    var channelEntity: ChannelMetadataEntity
    var selfMemberEntity: ChannelMemberEntity

    init(channelEntity: ChannelMetadataEntity, selfMemberEntity: ChannelMemberEntity) {
        self.channelId = channelEntity.id
        self.channelEntity = channelEntity
        self.selfMemberEntity = selfMemberEntity
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = "channel_profile_manage_page_title".localized
        view.backgroundColor = .bgColorPage
        addObservers()
    }

    // MARK: - Observer

    func addObservers() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(channelDidUpdate(_:)),
            name: .ChannelMetadataEntityDidUpserted,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(channelDidUpdate(_:)),
            name: .ChannelMemberDidUpserted,
            object: nil
        )
    }

    @objc
    private func channelDidUpdate(_ notification: Notification) {
        guard let id = notification.object as? String, id == channelId else {
            return
        }
        DispatchQueue.asyncMain { [weak self] in
            self?.reloadData()
        }
    }

    func reloadData() {
        if let channelEntity = ChannelMetadataOpr.shared.find(id: channelId) {
            self.channelEntity = channelEntity
        }
        if let selfMemberEntity = ChannelMemberOpr.shared.findSelf(channelId: channelId) {
            self.selfMemberEntity = selfMemberEntity
        }
        tableView.reloadData()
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
        tableView.delegate = self
        tableView.dataSource = self
        tableView.separatorStyle = .none
        ChatDetailCellType.allCases.forEach { type in
            tableView.register(type.cellClass, forCellReuseIdentifier: type.cellIdentifier)
        }
        return tableView
    }()
}

extension ChannelChatManageViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorPage
    }

    override var nx_shadowColor: UIColor? {
        return .bgColorSecondarycontainerActive
    }
}
