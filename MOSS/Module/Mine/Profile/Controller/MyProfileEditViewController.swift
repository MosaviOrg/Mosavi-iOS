//
//  MyProfileEditViewController.swift
//  MOSS
//

import MossClientUI
import UIKit
import SnapKit
import NXNavigationExtension

class MyProfileEditViewController: BaseViewController {

    private var viewModel: ProfileEditViewModel!
    // MARK: Life cycle
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .bgColorPage
        navigationItem.title = "profile_title".localized
        viewModel = ProfileEditViewModel(with: self)
        setupTableView()
        addObserver()
    }

    // MARK: Observer
    private func addObserver() {
        NotificationCenter.default.addObserver(self, selector: #selector(metadataDidChanged), name: .UserMetadataDidChangedNotification, object: nil)
    }

    @objc private func metadataDidChanged() {
        tableView.reloadData()
    }
    
    // MARK: TableView
    private func setupTableView() {
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }
    
    private let cellIdentifier = ProfileEditCell.self.description()
    lazy var tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .plain)
        tableView.backgroundColor = .clear
        tableView.delegate = self
        tableView.dataSource = self
        tableView.separatorStyle = .none
//        tableView.contentInsetAdjustmentBehavior = .never
        tableView.register(ProfileEditCell.self, forCellReuseIdentifier: cellIdentifier)
        return tableView
    }()
}

extension MyProfileEditViewController: UITableViewDelegate, UITableViewDataSource {
    private enum EditType: CaseIterable {
        case avatar
        case name
        case gender
        case about
        case region
        
        func title() -> String {
            switch self {
            case .avatar:
                return "profile_profile_photo".localized
            case .name:
                return "user_name_title".localized
            case .gender:
                return "gender_title".localized
            case .about:
                return "description_title".localized
            case .region:
                return "region_title".localized
            }
        }
        
        func cellType() -> ProfileEditCell.CellType {
            if self == .avatar {
                return .rightImage
            }
            return .rightText
        }
        
        func cellHeight() -> CGFloat {
            if self.cellType() == .rightImage {
                return ProfileEditBaseUI.imageCellHeight
            }
            return ProfileEditBaseUI.baseCellHeight
        }
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return EditType.allCases.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: cellIdentifier, for: indexPath)
        if let editCell = cell as? ProfileEditCell {
            let type = EditType.allCases[indexPath.row]
            editCell.cellType = type.cellType()
            editCell.leftTitle = type.title()
            if let account = AccountServiceInstance()?.userAccount {
                switch type {
                case .avatar:
                    editCell.rightImageURL = account.metadata?.pictureURL
                    editCell.rightImagePlaceHolder = .defaultAvatar
                case .name:
                    editCell.rightTitle = account.metadata?.userName
                case .gender:
                    editCell.rightTitle = account.metadata?.gender.displayString
                case .about:
                    editCell.rightTitle = account.metadata?.about
                case .region:
                    editCell.rightTitle = account.metadata?.location
                }
            }
            return editCell
        }
        return UITableViewCell()
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let type = EditType.allCases[indexPath.row]
        return type.cellHeight()
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let type = EditType.allCases[indexPath.row]
        switch type {
        case .avatar:
            let cell = tableView.cellForRow(at: indexPath) as? ProfileEditCell
            viewModel.editAvatarAction(avatarImage: cell?.rightImage)
        case .name:
            viewModel.editNameAction()
        case .gender:
            viewModel.editGenderAction()
        case .about:
            viewModel.editAboutAction()
        case .region:
            viewModel.editRegionAction()
        }
    }
}

extension MyProfileEditViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorPage
    }
}
