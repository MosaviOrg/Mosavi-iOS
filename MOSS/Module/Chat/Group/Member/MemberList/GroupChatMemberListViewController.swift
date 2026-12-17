//
//  GroupChatMemberListViewController.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import Foundation
import SnapKit

class GroupChatMemberListViewController: BaseViewController {

    let groupId: String
    init(groupId: String) {
        self.groupId = groupId
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = "group_member_list_title".localized
        view.backgroundColor = .bgColorPage
        reloadData()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.navigationBar.isHidden = false
        nx_navigationBar?.isHidden = false
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if searchBar.isHidden == false {
            navigationController?.navigationBar.isHidden = true
            nx_navigationBar?.isHidden = true
        }
        reloadData()
    }

    var groupEntity: GroupMetadataEntity?
    var selfMemberEntity: GroupMemberEntity?
    var memberPubkeyList: [String]?
    private func reloadData() {
        groupEntity = GroupMetadataOpr.shared.find(id: groupId)
        selfMemberEntity = GroupMemberOpr.shared.findSelf(groupId: groupId)
        let memberList = GroupMemberOpr.shared.find(id: groupId)
        memberPubkeyList = memberList.compactMap { entity in
            return entity.pubkey
        }
        collectionView.reloadData()
    }

    // MARK: - UI

    override func setupSubviews() {
        view.addSubview(collectionView)
        view.addSubview(searchView)
        view.addSubview(searchBar)
    }

    override func buildConstaints() {
        collectionView.snp.makeConstraints { make in
            if let nx_navigationBar {
                make.top.equalTo(nx_navigationBar.snp.bottom)
            }
            make.left.right.bottom.equalToSuperview()
        }
        searchBar.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            if let nx_navigationBar {
                make.top.equalTo(nx_navigationBar.snp.bottom)
            }
            make.height.equalTo(ChatBaseUI.Member.SearchCellHeight)
        }
        searchView.snp.makeConstraints { make in
            make.top.equalTo(searchBar.snp.bottom)
            make.left.right.bottom.equalToSuperview()
        }
    }

    lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical

        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .bgColorContainer
        collectionView.delegate = self
        collectionView.dataSource = self
        GroupChatMemberListCellType.allCases.forEach { type in
            collectionView.register(type.cellClass, forCellWithReuseIdentifier: type.cellIdentifier)
        }

        return collectionView
    }()

    lazy var searchBar: MossSearchBar = {
        let bar = MossSearchBar()
        bar.isHidden = true
        bar.alpha = 0.0
        bar.delegate = self
        return bar
    }()

    lazy var searchView: ChatMemberSearchView = {
        let config = ChatMemberSearchView.Configuration(mode: .groupMemberList, chatId: groupId)
        let view = ChatMemberSearchView(config: config)
        view.delegate = self
        view.isHidden = true
        return view
    }()
}

extension GroupChatMemberListViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorPage
    }
}
