//
//  GroupNoticeViewController.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import Foundation
import SnapKit
import MossKit

class GroupNoticeViewController: BaseViewController {

    let groupEntity: GroupMetadataEntity
    let memberEntity: GroupMemberEntity
    init(groupEntity: GroupMetadataEntity, memberEntity: GroupMemberEntity) {
        self.groupEntity = groupEntity
        self.memberEntity = memberEntity
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = "group_detail_group_notice".localized
        navigationItem.rightBarButtonItem = .init(customView: editButton)
        view.backgroundColor = .bgColorContainer
        updateUI()
    }

    var groupNotice: GroupNotice.Notice?
    var isNoticeEmpty: Bool {
        if let notice = groupNotice, notice.content.count > 0 {
            return false
        }
        return true
    }

    private func updateUI() {
        if let notice = groupEntity.notice {
            self.groupNotice = GroupNotice.decodeNotice(from: notice)
        }
        textView.text = groupNotice?.content
        setupHeader()
        switch memberEntity.role {
        case .admin, .owner:
            if isNoticeEmpty {
                editButtonAction()
            }
            tipLabel.isHidden = true
        case .member:
            editButton.isHidden = true
        }
    }

    private func setupHeader() {
        if let notice = groupNotice {
            headerView.updateUI(notice: notice)
        }
        headerView.isHidden = isNoticeEmpty
        let topInset = (isNoticeEmpty ? 0 : ChatBaseUI.Notice.headerHeight) + 10.0
        var bottomInset = 20.0
        // Show the footer tip at the bottom for group members
        if memberEntity.role == .member {
            bottomInset += ChatBaseUI.Notice.footerHeight
        }
        textView.textContainerInset = .init(top: topInset, left: 24, bottom: bottomInset, right: 24)
    }

    // MARK: - UI

    override func setupSubviews() {
        view.addSubview(textView)
        textView.addSubview(headerView)
        textView.addSubview(tipLabel)
    }

    override func buildConstaints() {
        guard let nx_navigationBar else { return }
        doneButton.snp.makeConstraints { make in
            if let titleLabel = doneButton.titleLabel {
                make.width.equalTo(titleLabel).inset(-8)
                make.height.equalTo(titleLabel).inset(-2)
            }
        }
        textView.snp.makeConstraints { make in
            make.top.equalTo(nx_navigationBar.snp.bottom).offset(10.0)
            make.left.right.equalToSuperview()
            make.bottom.equalToSuperview()
        }
        headerView.snp.makeConstraints { make in
            make.top.equalToSuperview()
            make.width.equalToSuperview().offset(-ChatBaseUI.Notice.lrPadding * 2)
            make.centerX.equalToSuperview()
            make.height.equalTo(ChatBaseUI.Notice.headerHeight)
        }
        tipLabel.snp.makeConstraints { make in
            if let view = textView.value(forKey: "_containerView") as? UIView {
                make.top.equalTo(view.snp.bottom).offset(-20.0)
            }
            make.centerX.equalToSuperview()
        }
    }

    lazy var doneButton: CustomButton = {
        let button = CustomButton()
        button.titleColor = .white100
        button.backgroundColor = .brand7
        button.titleFont = .pingFangSemibold(ofSize: .titleMedium)
        button.titleText = "universal_done_button".localized
        button.layer.cornerRadius = 4.0
        button.layer.masksToBounds = true
        button.addTarget(self, action: #selector(doneButtonAction), for: .touchUpInside)
        return button
    }()

    lazy var editButton: CustomButton = {
        let button = CustomButton()
        button.titleColor = .textColorPrimary
        button.titleFont = .pingFangSemibold(ofSize: .titleMedium)
        button.titleText = "universal_edit_button".localized
        button.addTarget(self, action: #selector(editButtonAction), for: .touchUpInside)
        return button
    }()

    lazy var cancelButton: CustomButton = {
        let button = CustomButton()
        button.titleColor = .textColorPrimary
        button.titleFont = .pingFangSemibold(ofSize: .titleMedium)
        button.titleText = "universal_cancel_button".localized
        button.addTarget(self, action: #selector(cancelButtonAction), for: .touchUpInside)
        return button
    }()

    lazy var headerView: GroupNoticeHeaderView = {
        let view = GroupNoticeHeaderView(groupEntity: groupEntity)
        return view
    }()

    lazy var textView: UITextView = {
        let textView = UITextView()
        textView.layer.cornerRadius = 6.0
        textView.layer.masksToBounds = true
        textView.backgroundColor = .bgColorContainer
        let topInset = ChatBaseUI.Notice.headerHeight + 10.0
        let bottomInset = ChatBaseUI.Notice.footerHeight + 20.0
        textView.textContainerInset = .init(top: topInset, left: 24, bottom: bottomInset, right: 24)
        textView.font = UIFont.pingFangRegular(ofSize: .bodyMedium)
        textView.textColor = .textColorPrimary
//        textView.returnKeyType = .next
        textView.delegate = self
//        textView.keyboardDismissMode = .onDrag
        textView.kbMoving.enable = false
        textView.isEditable = false
        textView.isScrollEnabled = true
        return textView
    }()

    lazy var tipLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .bodySmall)
        label.textColor = .textColorPlaceholder
        label.text = "group_notice_reject_edit".localized
        return label
    }()
}

extension GroupNoticeViewController: UITextViewDelegate {

}

extension GroupNoticeViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorPage
    }
    override var nx_shadowColor: UIColor? {
        return .bgColorSecondarycontainerActive
    }
}
