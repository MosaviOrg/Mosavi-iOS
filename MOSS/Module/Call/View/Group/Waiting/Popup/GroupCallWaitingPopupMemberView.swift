//
//  GroupCallWaitingPopupMemberView.swift
//  MOSS
//

import MossClientUI
import MossClientNet
import MossKit
import SnapKit
import SDWebImage

class GroupCallWaitingPopupMemberView: BaseView {

    private(set) var groupName: String?
    func updateGroupName(groupName: String?) {
        self.groupName = groupName
        updateUI()
    }

    private(set) var members: [GroupCallingMainMemberModel] = []
    func updateMemberView(members: [GroupCallingMainMemberModel]) {
        self.members = members
        updateUI()
    }

    private func updateUI() {
        if let groupName {
            var numberStr = "\(members.count) "
            let groupName = " \(groupName)"
            numberStr += String(format: "group_call_float_call_request_member_count_ios".localized, groupName)
            numberLabel.text = numberStr
        }

        stackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        guard members.count > 0 else {
            return
        }
        let stackWidth = CGFloat(members.count) * (avatarSize + spacing) - spacing
        stackView.snp.remakeConstraints { make in
            make.top.equalTo(numberLabel.snp.bottom).offset(6)
            make.left.equalToSuperview()
            make.width.equalTo(stackWidth)
            make.height.equalTo(avatarSize)
        }

        members.forEach { model in
            let imageView = UIImageView()
            imageView.contentMode = .scaleAspectFill
            imageView.layer.cornerRadius = 4.0
            imageView.layer.masksToBounds = true
            let avatarURL = model.avatar
            imageView.sd_setImage(with: avatarURL, placeholderImage: .defaultAvatar)
            imageView.snp.makeConstraints { make in
                make.size.equalTo(CGSize(width: avatarSize, height: avatarSize))
            }
            stackView.addArrangedSubview(imageView)
        }
    }

    // MARK: - UI

    private let avatarSize: CGFloat = 20
    private let spacing: CGFloat = 2

    override func setupSubviews() {
        addSubview(numberLabel)
        addSubview(stackView)
    }

    override func buildConstraints() {
        numberLabel.snp.makeConstraints { make in
            make.top.left.right.equalToSuperview()
            make.height.equalTo(16)
        }
        stackView.snp.makeConstraints { make in
            make.top.equalTo(numberLabel.snp.bottom).offset(6)
            make.left.width.equalToSuperview()
            make.height.equalTo(avatarSize)
        }
    }

    lazy var numberLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .bodySmall)
        label.textColor = .white55
        label.textAlignment = .left
        label.numberOfLines = 1
        return label
    }()

    lazy var stackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.alignment = .leading
        stackView.spacing = spacing
        return stackView
    }()

}
