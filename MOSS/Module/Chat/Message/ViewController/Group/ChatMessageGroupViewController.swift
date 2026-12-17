//
//  ChatMessageGroupViewController.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import UIKit
import SnapKit
import MossKit

class ChatMessageGroupViewController: ChatMessageBaseViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        refreshUI()
        addObservers()
    }

    // MARK: - Data

    var groupId: String { config.chatId }

    var groupEntity: GroupMetadataEntity?
    var selfMemberEntity: GroupMemberEntity?
    func refreshUI() {
        let oldOnScreenName = groupEntity?.onScreenNames
        chatEntity = ChatOpr.shared.find(id: groupId)
        groupEntity = GroupMetadataOpr.shared.find(id: groupId)
        selfMemberEntity = GroupMemberOpr.shared.findSelf(groupId: groupId)

        navigationItem.titleView = titleView
        topView.reloadData(groupEntity: groupEntity, selfMemberEntity: selfMemberEntity)

        if groupEntity?.onScreenNames != oldOnScreenName {
            manager?.reloadMemberInfoLine()
        }

        // Hide chatBar if the user is not a member of the group
        let selfIsMember = selfMemberEntity != nil
        chatBar.isHidden = !selfIsMember

        bottomView.isHidden = selfIsMember
        bottomView.refreshUI(groupEntity: groupEntity)
    }

    // MARK: - override

    override func setupSubviews() {
        super.setupSubviews()
        view.addSubview(topView)
        view.addSubview(bottomView)
        if let nx_navigationBar {
            topView.top = nx_navigationBar.bottom
        }
        bottomView.bottom = view.height - SAFE_AREA_INSETS.bottom
    }

    override var titleView: UIView? {
        let view = UIView()
        titleLabel.text = titleNameText
        countLabel.text = memberCountText
        let titleStackView = makeTitleStackView()

        if let ttl = chatEntity?.metadata?.barTTL, ttl > 0 {
            let ttlView = ChatTTLTip(ttl: ttl)
            titleLabel.font = .pingFangSemibold(ofSize: .titleMedium)
            countLabel.font = .pingFangSemibold(ofSize: .titleMedium)
            view.addSubview(titleStackView)
            view.addSubview(ttlView)
            titleStackView.snp.makeConstraints { make in
                make.top.equalToSuperview()
                make.centerX.equalToSuperview()
                make.left.greaterThanOrEqualToSuperview()
                make.right.lessThanOrEqualToSuperview()
                make.height.equalTo(20.0)
            }
            ttlView.snp.makeConstraints { make in
                make.top.equalTo(titleStackView.snp.bottom)
                make.left.right.bottom.equalToSuperview()
            }
        } else if let remark = groupEntity?.remark, remark.count > 0 {
            titleLabel.font = .pingFangSemibold(ofSize: .titleMedium)
            countLabel.font = .pingFangSemibold(ofSize: .titleMedium)
            subTitleLabel.text = groupEntity?.name
            view.addSubview(titleStackView)
            view.addSubview(subTitleLabel)
            titleStackView.snp.makeConstraints { make in
                make.top.equalToSuperview()
                make.centerX.equalToSuperview()
                make.left.greaterThanOrEqualToSuperview()
                make.right.lessThanOrEqualToSuperview()
                make.height.equalTo(20.0)
            }
            subTitleLabel.snp.makeConstraints { make in
                make.top.equalTo(titleStackView.snp.bottom)
                make.left.right.bottom.equalToSuperview()
            }
        } else {
            titleLabel.font = .pingFangSemibold(ofSize: .titleLarge)
            countLabel.font = .pingFangSemibold(ofSize: .titleLarge)
            view.addSubview(titleStackView)
            titleStackView.snp.makeConstraints { make in
                make.top.bottom.equalToSuperview()
                make.centerX.equalToSuperview()
                make.left.greaterThanOrEqualToSuperview()
                make.right.lessThanOrEqualToSuperview()
            }
        }
        return view
    }

    override func beginGroupCall() {
        super.beginGroupCall()
        showGroupCallList()
    }

    // MARK: - Message Menu

    override func shouldShowMessageMenuItem(_ type: MessageMenuType, model: MessageModel) -> Bool {
        switch type {
        case .quote:
            return selfMemberEntity != nil && groupEntity?.disbanded != true
        default:
            return super.shouldShowMessageMenuItem(type, model: model)
        }
    }

    override func canHandleMessageMenuItem(_ type: MessageMenuType, model: MessageModel) -> Bool {
        switch type {
        case .quote:
            return selfMemberEntity != nil && groupEntity?.disbanded != true
        default:
            return super.canHandleMessageMenuItem(type, model: model)
        }
    }

    // MARK: - UI

    private var titleNameText: String {
        var title = groupId
        if let remark = groupEntity?.remark, remark.count > 0 {
            title = remark
        } else if let name = groupEntity?.name, name.count > 0 {
            title = name
        }
        return title
    }

    private var memberCountText: String {
        let memberCount = GroupMemberOpr.shared.countMembers(for: groupId) ?? 0
        return "(\(memberCount))"
    }

    private func makeTitleStackView() -> UIStackView {
        let stackView = UIStackView(arrangedSubviews: [titleLabel, countLabel])
        stackView.axis = .horizontal
        stackView.alignment = .center
        stackView.spacing = 0
        return stackView
    }

    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleLarge)
        label.textColor = .textColorPrimary
        label.numberOfLines = 1
        label.textAlignment = .center
        label.lineBreakMode = .byTruncatingTail
        label.setContentCompressionResistancePriority(.defaultHigh, for: .horizontal)
        label.setContentHuggingPriority(.defaultLow, for: .horizontal)
        return label
    }()

    lazy var countLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleLarge)
        label.textColor = .textColorPrimary
        label.numberOfLines = 1
        label.textAlignment = .left
        label.setContentCompressionResistancePriority(.required, for: .horizontal)
        label.setContentHuggingPriority(.required, for: .horizontal)
        return label
    }()

    lazy var subTitleLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .bodyExtraSmall)
        label.textColor = .textColorPrimary
        label.numberOfLines = 1
        label.textAlignment = .center
        label.lineBreakMode = .byTruncatingTail
        label.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        label.setContentHuggingPriority(.defaultLow, for: .horizontal)
        return label
    }()

    lazy var topView: GroupMessageTopView = {
        let view = GroupMessageTopView(groupId: self.groupId)
        view.delegate = self
        return view
    }()

    lazy var bottomView: ChatMessageBottomView = {
        let view = ChatMessageBottomView(groupId: self.groupId)
        view.isHidden = true
        return view
    }()
}
