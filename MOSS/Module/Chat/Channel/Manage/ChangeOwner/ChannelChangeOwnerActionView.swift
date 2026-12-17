//
//  ChannelChangeOwnerActionView.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import MossKit
import SnapKit

final class ChannelChangeOwnerActionView: BaseView {
    var cancelAction: (() -> Void)?
    var acceptAction: (() -> Void)?
    var rejectAction: (() -> Void)?

    func updateUI(selfMemberEntity: ChannelMemberEntity?, info: ChannelOwnerTransferInfo?) {
        cancelButton.isHidden = true
        acceptButton.isHidden = true
        rejectButton.isHidden = true
        if selfMemberEntity?.role == .owner {
            // show cancel
            cancelButton.isHidden = false
        } else if info?.targetPubkey == selfMemberEntity?.pubkey {
            // show accept/reject
            acceptButton.isHidden = false
            rejectButton.isHidden = false
        }
    }

    override func setupSubviews() {
        addSubview(cancelButton)
        addSubview(acceptButton)
        addSubview(rejectButton)
    }

    override func buildConstraints() {
        cancelButton.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.bottom.equalToSuperview()
            make.width.equalTo(154)
            make.height.equalTo(40)
        }
        rejectButton.snp.makeConstraints { make in
            make.bottom.equalToSuperview()
            make.centerX.equalToSuperview()
        }
        acceptButton.snp.makeConstraints { make in
            make.bottom.equalTo(rejectButton.snp.top).offset(-20)
            make.centerX.equalToSuperview()
            make.size.equalTo(cancelButton)
        }
    }

    private lazy var cancelButton: CustomButton = {
        let button = CustomButton()
        button.titleFont = .pingFangSemibold(ofSize: .markLarge)
        button.titleColor = .white100
        button.titleText = "group_transfer_ownership_page_invite_pending_withdraw_btn".localized
        button.backgroundColor = .brand7
        button.layer.cornerRadius = 4.0
        button.layer.masksToBounds = true
        button.addActionBlock { [weak self] _ in
            self?.cancelAction?()
        }
        return button
    }()

    private lazy var acceptButton: CustomButton = {
        let button = CustomButton()
        button.titleFont = .pingFangSemibold(ofSize: .markLarge)
        button.titleColor = .white100
        button.titleText = "group_transfer_ownership_page_invite_pending_accept_btn".localized
        button.backgroundColor = .brand7
        button.layer.cornerRadius = 4.0
        button.layer.masksToBounds = true
        button.addActionBlock { [weak self] _ in
            self?.acceptAction?()
        }
        return button
    }()

    private lazy var rejectButton: CustomButton = {
        let button = CustomButton()
        button.titleFont = .pingFangRegular(ofSize: .bodyMedium)
        button.titleColor = .error5
        button.titleText = "group_transfer_ownership_page_invite_pending_decline_btn".localized
        button.backgroundColor = .clear
        button.addActionBlock { [weak self] _ in
            self?.rejectAction?()
        }
        return button
    }()
}
