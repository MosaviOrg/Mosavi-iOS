//
//  ChannelChangeOwnerViewController.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import MossKit
import SnapKit

final class ChannelChangeOwnerViewController: BaseViewController {
    let channelId: String
    init(channelId: String) {
        self.channelId = channelId
        super.init(nibName: nil, bundle: nil)
    }

    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    var channelMetadata: ChannelMetadataEntity?
    var selfMemberEntity: ChannelMemberEntity?
    var info: ChannelOwnerTransferInfo?

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .bgColorPage

        channelMetadata = ChannelMetadataOpr.shared.find(id: channelId)
        selfMemberEntity = ChannelMemberOpr.shared.findSelf(channelId: channelId)
        info = channelService?.dbCoordinator.ownerTransferData[channelId]

        if info?.targetPubkey == selfMemberEntity?.pubkey {
            bulletLabel.setBulletText("channel_transfer_ownership_page_invite_pending_tips_recipient".localized)
        } else {
            bulletLabel.setBulletText("channel_transfer_ownership_page_invite_pending_tips".localized)
        }
        infoView.updateUI(
            channelMetadata: channelMetadata,
            selfMemberEntity: selfMemberEntity,
            info: info
        )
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
        label.text = "channel_transfer_ownership_transfer_menu".localized
        label.textAlignment = .center
        return label
    }()

    private lazy var bulletLabel: BulletLabel = {
        let label = BulletLabel()
        return label
    }()

    private lazy var infoView: ChannelChangeOwnerInfoView = {
        let view = ChannelChangeOwnerInfoView()
        return view
    }()

    private lazy var actionView: ChannelChangeOwnerActionView = {
        let view = ChannelChangeOwnerActionView()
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

extension ChannelChangeOwnerViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorPage
    }
}

extension ChannelChangeOwnerViewController {
    func cancel() {
        guard let info else {
            return
        }
        let applyId = info.applyId
        let targetPubkey = info.targetPubkey
        let name = ChannelMemberOpr.shared.findChannelUserName(channelId: channelId, pubkey: targetPubkey)
        let title = "channel_transfer_ownership_page_withdraw_invitation_confirm_popup_content".localizedFormat(name)
        MSAlert.showAlert(
            title: title,
            rightActionTitle: "universal_ok_button".localized,
            rightHandler: { [weak self] in
                self?.performAction(applyId: applyId, action: .cancel)
            }
        )
    }

    func accept() {
        guard let info else {
            return
        }
        performAction(applyId: info.applyId, action: .accept)
    }

    func reject() {
        guard let info else {
            return
        }
        performAction(applyId: info.applyId, action: .reject)
    }

    private func performAction(
        applyId: String,
        action: ChannelTransferOwnerActionRequestParams.Action
    ) {
        Task { @MainActor [weak self] in
            guard let self else { return }
            beginLoading()
            do {
                _ = try await channelService?.changeChannelOwnerAction(
                    channelId: channelId,
                    applyId: applyId,
                    action: action
                )
                endLoading()
                dismiss()
            } catch {
                handleActionError(error)
            }
        }
    }

    @MainActor
    private func handleActionError(_ error: Swift.Error) {
        endLoading()
        let shouldDismiss = error.mossApiCode == .channelOwnerTransferInvalidated
        error.showApiErrorToast(from: navigationController)
        guard shouldDismiss else { return }
        dismiss()
    }
}
