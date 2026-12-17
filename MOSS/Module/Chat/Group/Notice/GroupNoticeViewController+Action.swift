//
//  GroupNoticeViewController+Action.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import Foundation
import SnapKit
import MossKit

extension GroupNoticeViewController {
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
        // Only trim trailing whitespace from the notice content
        let noticeText = textView.text.trimmingTrailing
        if noticeText.isEmpty {
            showClearNoticeConfirm(text: noticeText)
            return
        }
        showPostNoticeConfirm(text: noticeText)
    }
}

private extension GroupNoticeViewController {
    func showPostNoticeConfirm(text: String) {
        MSAlert.showAlert(
            title: "group_notice_post_desc".localized,
            rightActionTitle: "group_notice_post_button".localized,
            rightHandler: { [weak self] in
                self?.finishEditNotice(text: text)
            }
        )
    }

    func showClearNoticeConfirm(text: String) {
        MSAlert.showAlert(
            title: "group_notice_clear_desc".localized,
            rightActionTitle: "group_notice_clear_button".localized,
            rightActionColor: .error6,
            rightHandler: { [weak self] in
                self?.finishEditNotice(text: text)
            }
        )
    }

    func finishEditNotice(text: String) {
        let loadingView = MSAlert.loadingToast(from: self)
        loadingView.presentAlert()
        Task { [weak self] in
            guard let self else { return }
            do {
                let noticeJsonString = self.makeNoticeJsonString(text: text)
                try await groupService?.updateMetadataInfoV2(id: self.groupEntity.id, notice: noticeJsonString)
                try? GroupMetadataOpr.shared.updateNotice(id: self.groupEntity.id, notice: noticeJsonString)

                await MainActor.run {
                    loadingView.dismissAlert()
                    self.navigationController?.popViewController(animated: true)
                }
            } catch {
                ChatELog("Group notice edit error: \(error)")
                await MainActor.run {
                    loadingView.dismissAlert()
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
