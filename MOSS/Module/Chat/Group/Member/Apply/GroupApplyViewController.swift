//
//  GroupApplyViewController.swift
//  MOSS
//

import MossClientUI
import MossClientNet
import Foundation
import SDWebImage
import SnapKit
import MossKit

class GroupApplyViewController: BaseViewController {
    struct Configuration {
        let groupId: String
        let avatarURL: URL?
        let name: String?
        let createdAt: Int64
        let sharePubkey: String?
        let version: String?
        let sig: String?

        init(groupId: String, avatarURL: URL?, name: String?, createdAt: Int64, sharePubkey: String?, version: String?, sig: String?) {
            self.groupId = groupId
            self.avatarURL = avatarURL
            self.name = name
            self.createdAt = createdAt
            self.sharePubkey = sharePubkey
            self.version = version
            self.sig = sig
        }

        var checkDate: Bool {
            let shareDate = Date(timeIntervalSince1970: TimeInterval(createdAt))
            return shareDate.isWithinXXDays(xx: 7)
        }
    }

    let config: Configuration
    init(config: Configuration) {
        self.config = config
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .bgColorContainer
        updateUI()
    }

    private func updateUI() {
        if config.checkDate {
            groupAvatarView.sd_setImage(with: config.avatarURL, placeholderImage: .defaultGroupAvatar)
            groupNameLabel.text = config.name
        } else {
            groupAvatarView.image = .groupRequestError
            groupNameLabel.text = "group_join_request_check_invitation_expired".localized

            requestButton.backgroundColor = .bgColorSecondarycontainer
            requestButton.titleColor = .brand7
            requestButton.titleText = "universal_ok_button".localized
        }
    }

    @objc func requestButtonAction() {
        guard config.checkDate else {
            navigationController?.popViewController(animated: true)
            return
        }
        requestJoinGroup()
    }

    // MARK: - UI

    override func setupSubviews() {
        view.addSubview(groupAvatarView)
        view.addSubview(groupNameLabel)
        view.addSubview(requestButton)
    }

    override func buildConstaints() {
        guard let nx_navigationBar else { return }
        groupAvatarView.snp.makeConstraints { make in
            make.width.height.equalTo(80.0)
            make.top.equalTo(nx_navigationBar.snp.bottom).offset(50.0)
            make.centerX.equalToSuperview()
        }
        groupNameLabel.snp.makeConstraints { make in
            make.top.equalTo(groupAvatarView.snp.bottom).offset(20.0)
            make.centerX.equalToSuperview()
            make.horizontalEdges.equalToSuperview().inset(18.0)
        }
        requestButton.snp.makeConstraints { make in
            make.horizontalEdges.equalToSuperview().inset(18.0)
            make.height.equalTo(40.0)
            make.bottom.equalToSuperview().inset(SAFE_AREA_INSETS.bottom + 24.0)
        }
    }

    lazy var groupAvatarView: UIImageView = {
        let imageView = UIImageView()
        imageView.layer.cornerRadius = 4.0
        imageView.layer.masksToBounds = true
        return imageView
    }()

    lazy var groupNameLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .headlineSmall)
        label.textColor = .textColorPrimary
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()

    lazy var requestButton: CustomButton = {
        let button = CustomButton()
        button.backgroundColor = .brand7
        button.layer.cornerRadius = 4.0
        button.layer.masksToBounds = true
        button.titleFont = .pingFangSemibold(ofSize: .markLarge)
        button.titleColor = .white100
        button.titleText = "group_join_request_check_join_button".localized
        button.addTarget(self, action: #selector(requestButtonAction), for: .touchUpInside)
        return button
    }()
}

extension GroupApplyViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorContainer
    }
}
