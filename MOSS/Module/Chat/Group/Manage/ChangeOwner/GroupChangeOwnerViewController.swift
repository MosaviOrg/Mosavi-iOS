//
//  GroupChangeOwnerViewController.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import MossKit
import SnapKit

class GroupChangeOwnerViewController: BaseViewController {

    let groupId: String
    init(groupId: String) {
        self.groupId = groupId
        super.init(nibName: nil, bundle: nil)
    }

    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    var groupMetadata: GroupMetadataEntity?
    var selfMemberEntity: GroupMemberEntity?
    var info: GroupChangeOwnerInfo?

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .bgColorPage

        groupMetadata = GroupMetadataOpr.shared.find(id: groupId)
        selfMemberEntity = GroupMemberOpr.shared.findSelf(groupId: groupId)
        info = groupService?.dbCoordinator.changeOwnerData[groupId]

        if info?.targetPubkey == selfMemberEntity?.pubkey {
            bulletLabel.setBulletText("group_transfer_ownership_page_invite_pending_tips_recipient".localized)
        } else {
            bulletLabel.setBulletText("group_transfer_ownership_page_invite_pending_tips".localized)
        }
        infoView.updateUI(groupMetadata: groupMetadata, selfMemberEntity: selfMemberEntity, info: info)
        actionView.updateUI(selfMemberEntity: selfMemberEntity, info: info)
    }

    override func setupSubviews() {
        view.addSubview(contentStackView)

        contentStackView.addArrangedSubview(titleLabel)
        contentStackView.setCustomSpacing(22, after: titleLabel)

        contentStackView.addArrangedSubview(bulletLabel)
        contentStackView.setCustomSpacing(58, after: bulletLabel)

        contentStackView.addArrangedSubview(infoView)

        view.addSubview(actionView)
    }

    override func buildConstaints() {
        contentStackView.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide).offset(36)
            make.left.right.equalToSuperview().inset(36)
            make.bottom.lessThanOrEqualTo(view.safeAreaLayoutGuide).inset(24)
        }
        actionView.snp.makeConstraints { make in
            make.left.right.equalToSuperview().inset(36)
            make.bottom.equalTo(view.safeAreaLayoutGuide).inset(90)
            make.height.equalTo(120)
        }
    }

    private lazy var contentStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.alignment = .fill
        stackView.distribution = .fill
        stackView.spacing = 0
        return stackView
    }()

    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.textColor = .textColorPrimary
        label.font = .pingFangSemibold(ofSize: .titleLarge)
        label.text = "group_transfer_ownership_menu".localized
        label.textAlignment = .center
        return label
    }()

    private lazy var bulletLabel: BulletLabel = {
        let label = BulletLabel()
        return label
    }()

    private lazy var infoView: GroupChangeOwnerInfoView = {
        let view = GroupChangeOwnerInfoView()
        return view
    }()

    private lazy var actionView: GroupChangeOwnerActionView = {
        let view = GroupChangeOwnerActionView()
        view.cancelAction = { [weak self] in
            self?.cancel()
        }
        view.acceptAction = { [weak self] in
            self?.accept()
        }
        view.rejectAction = { [weak self] in
            self?.reject()
        }
        return view
    }()
}

extension GroupChangeOwnerViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorPage
    }
}
