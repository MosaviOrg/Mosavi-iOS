//
//  ChannelNoticeViewController+Action.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import Foundation
import SnapKit
import MossKit

extension ChannelNoticeViewController {
    @objc
    func editButtonAction() {
        navigationItem.rightBarButtonItem = .init(customView: doneButton)
        navigationItem.leftBarButtonItem = .init(customView: cancelButton)
        textView.isEditable = true
        textView.becomeFirstResponder()

        guard let nx_navigationBar else { return }
        textView.snp.remakeConstraints { make in
            make.top.equalTo(nx_navigationBar.snp.bottom).offset(10.0)
            make.left.right.equalToSuperview()
            make.height.equalTo(320.0)
        }
    }

    @objc
    func cancelButtonAction() {
        navigationController?.popViewController(animated: true)
    }

    @objc
    func doneButtonAction() {
        let noticeText = (textView.text ?? "").trimmingTrailing
        if noticeText.isEmpty {
            showClearNoticeConfirm(text: noticeText)
            return
        }
        showPostNoticeConfirm(text: noticeText)
    }
}

private extension ChannelNoticeViewController {
    func showPostNoticeConfirm(text: String) {
        MSAlert.showAlert(
            title: "channel_profile_announcement_publish_confirm_popup_content".localized,
            rightActionTitle: "group_notice_post_button".localized,
            rightHandler: { [weak self] in
                self?.finishEditNotice(text: text)
            }
        )
    }

    func showClearNoticeConfirm(text: String) {
        MSAlert.showAlert(
            title: "channel_profile_announcement_clear_confirm_popup_content".localized,
            rightActionTitle: "group_notice_clear_button".localized,
            rightActionColor: .error6,
            rightHandler: { [weak self] in
                self?.finishEditNotice(text: text)
            }
        )
    }

    func finishEditNotice(text: String) {
        beginLoading()
        Task { [weak self] in
            guard let self else { return }
            do {
                let noticeJsonString = self.makeNoticeJsonString(text: text)
                if let channelService {
                    _ = try await channelService.updateChannelNotice(id: self.channelEntity.id, notice: noticeJsonString)
                } else {
                    try ChannelMetadataOpr.shared.updateNotice(id: self.channelEntity.id, notice: noticeJsonString)
                }
                await MainActor.run {
                    self.endLoading()
                    self.navigationController?.popViewController(animated: true)
                }
            } catch {
                ChatELog("Channel notice edit error: \(error)")
                await MainActor.run {
                    self.endLoading()
                    error.showApiErrorToast()
                }
            }
        }
    }

    func makeNoticeJsonString(text: String) -> String {
        guard !text.isEmpty else {
            return ""
        }
        let createdAt = Int64(Date().currentTimestamp)
        let notice = GroupNotice.Notice(content: text, author: memberEntity.pubkey, createdAt: createdAt)
        return notice.toJsonString() ?? ""
    }
}
