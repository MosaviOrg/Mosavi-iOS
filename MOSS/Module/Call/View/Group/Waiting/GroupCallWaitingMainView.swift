//
//  GroupCallWaitingMainView.swift
//  MOSS
//

import MossClientUI
import MossClientNet
import MossClientDB
import MossKit
import SnapKit
import SDWebImage

class GroupCallWaitingMainView: BaseView {

    let groupName: String
    let callerMetadata: UserMetadataEntity?
    init(groupName: String, callerMetadata: UserMetadataEntity?) {
        self.groupName = groupName
        self.callerMetadata = callerMetadata
        super.init(frame: .zero)
    }

    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private(set) var members: [GroupCallingMainMemberModel] = []
    public func updateMemberView(members: [GroupCallingMainMemberModel]) {
        self.members = members
        updateUI()
    }

    private func updateUI() {
        let avatarURL = callerMetadata?.pictureURL
        callerAvatarView.sd_setImage(with: avatarURL, placeholderImage: .defaultAvatar)
        callerNameLabel.text = callerMetadata?.aliasUserName

        memberView.updateMemberView(members: members)
    }

    // MARK: - UI

    override func setupSubviews() {
        addSubview(callerAvatarView)
        addSubview(callerNameLabel)
        addSubview(descLabel)
        addSubview(memberView)
    }

    override func buildConstraints() {
        memberView.snp.makeConstraints { make in
            make.top.equalTo(self.snp.centerY)
            make.centerX.equalToSuperview()
            make.width.equalToSuperview()
        }
        descLabel.snp.makeConstraints { make in
            make.height.equalTo(20)
            make.width.equalToSuperview().offset(-48)
            make.bottom.equalTo(self.snp.centerY).offset(-36)
            make.centerX.equalToSuperview()
        }
        callerNameLabel.snp.makeConstraints { make in
            make.height.equalTo(28)
            make.width.equalTo(descLabel)
            make.bottom.equalTo(descLabel.snp.top).offset(-8)
            make.centerX.equalToSuperview()
        }
        callerAvatarView.snp.makeConstraints { make in
            make.width.height.equalTo(88)
            make.bottom.equalTo(callerNameLabel.snp.top).offset(-8)
            make.centerX.equalToSuperview()
        }
    }

    lazy var callerAvatarView: UIImageView = {
        let view = UIImageView()
        view.contentMode = .scaleAspectFill
        view.layer.cornerRadius = 8
        view.layer.masksToBounds = true
        return view
    }()

    lazy var callerNameLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleExtraLarge)
        label.textColor = .white100
        label.textAlignment = .center
        return label
    }()

    lazy var descLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .titleMedium)
        label.textColor = .white100
        label.textAlignment = .center
        label.text = "group_call_float_call_request_desc".localized
        return label
    }()

    lazy var memberView: GroupCallWaitingMemberView = {
        let view = GroupCallWaitingMemberView(groupName: groupName)
        return view
    }()
}
