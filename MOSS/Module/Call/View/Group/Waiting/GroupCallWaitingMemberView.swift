//
//  GroupCallWaitingMemberView.swift
//  MOSS
//

import MossClientUI
import MossClientNet
import MossKit
import SnapKit
import SDWebImage

class GroupCallWaitingMemberView: BaseView {

    private let maxAvatars = 14
    private let avatarSize: CGFloat = 40
    private let lrSpacing: CGFloat = 2
    private let tbSpacing: CGFloat = 6

    let groupName: String
    init(groupName: String) {
        self.groupName = groupName
        super.init(frame: .zero)
    }

    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private(set) var members: [GroupCallingMainMemberModel] = []
    func updateMemberView(members: [GroupCallingMainMemberModel]) {
        self.members = members
        updateUI()
    }

    private func updateUI() {
        var desc = "\(members.count) "
        let groupDesc = " \(groupName)"
        desc += String(format: "group_call_float_call_request_member_count_ios".localized, groupDesc)
        descLabel.text = desc

        [stackView1, stackView2, stackView3].forEach { $0.arrangedSubviews.forEach { $0.removeFromSuperview() } }

        let firstRow = members.prefix(5)
        let secondRow = members.dropFirst(5).prefix(5)
        let thirdRow = members.dropFirst(10)
        addAvatars(firstRow, to: stackView1)
        addAvatars(secondRow, to: stackView2)
        addAvatars(thirdRow, to: stackView3)
    }

    private func addAvatars(_ models: ArraySlice<GroupCallingMainMemberModel>, to stackView: UIStackView) {
        let stackWidth = CGFloat(models.count) * avatarSize + CGFloat(models.count - 1) * lrSpacing
        stackView.snp.makeConstraints { make in
            make.height.equalTo(avatarSize)
            make.width.equalTo(max(stackWidth, 0.0))
        }
        models.forEach { model in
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

    override func setupSubviews() {
        addSubview(descLabel)
        addSubview(containerStackView)
    }

    override func buildConstraints() {
        descLabel.snp.makeConstraints { make in
            make.top.equalToSuperview()
            make.width.equalToSuperview()
        }
        containerStackView.snp.makeConstraints { make in
            make.top.equalTo(descLabel.snp.bottom).offset(4)
            make.centerX.equalToSuperview()
            make.width.equalToSuperview()
            make.height.equalTo(avatarSize * 3 + tbSpacing * 2)
        }
    }

    lazy var descLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .titleSmall)
        label.textColor = .white55
        label.textAlignment = .center
        label.lineBreakMode = .byWordWrapping
        label.numberOfLines = 2
        return label
    }()

    private lazy var stackView1: UIStackView = createStackView()
    private lazy var stackView2: UIStackView = createStackView()
    private lazy var stackView3: UIStackView = createStackView()

    private func createStackView() -> UIStackView {
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.alignment = .center
        stackView.spacing = lrSpacing
        return stackView
    }

    private lazy var containerStackView: UIStackView = {
        let stackView = UIStackView(arrangedSubviews: [stackView1, stackView2, stackView3])
        stackView.axis = .vertical
        stackView.alignment = .center
        stackView.spacing = tbSpacing
        return stackView
    }()
}
