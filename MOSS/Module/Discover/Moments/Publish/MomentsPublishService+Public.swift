//
//  MomentsPublishService+Public.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import MossKit

extension MomentsPublishService {
    @MainActor func startPublish(enterFrom: PublishEnterFrom) {
        MMILog("MomentsPublishService Start publish from \(enterFrom)")
        if let draft = Self.loadDraft() {
            MMILog("MomentsPublishService load draft: \(draft)")
            self.publishEnterFrom = enterFrom
            self.publishInitDraft = draft
            presentPublishPage()
            return
        }
        MMILog("MomentsPublishService No draft found, present sheet")
        MSSheet.showSheetWithoutTitle(from: topNav) { sheet in
            sheet.addItemView(
                title: "chat_panel_camera".localized,
                dismissAnimated: false
            ) { [weak self] in
                self?.presentCamera(enterFrom: enterFrom)
            }
            sheet.addItemView(
                title: "media_upload_album".localized,
                dismissAnimated: false
            ) { [weak self] in
                self?.presentPhotoLibrary(enterFrom: enterFrom)
            }
            sheet.addSeparatorView()
            sheet.addCancelItemView()
        }
    }

    @MainActor func presentPublishPage() {
        MMDLog("MomentsPublishService Present publish page")
        let enterFrom = publishEnterFrom ?? .square
        let publishVC = MomentsPublishViewController(enterFrom: enterFrom, initDraft: publishInitDraft)
        publishVC.deinitBlock = { [weak self] isPublish in
            guard let self else { return }
            exitPublish(isPublish: isPublish)
        }
        let nav = BaseNavigationController(rootViewController: publishVC)
        let topNav = self.publishFromVC ?? self.topNav
        topNav?.present(nav, animated: true)
    }

    func clearPublish() {
        MMILog("MomentsPublishService clear publish")
        self.publishEnterFrom = nil
        self.publishInitDraft = nil
        self.publishFromVC = nil
    }

    func start() {
        MMILog("MomentsPublishService start")
        // Find the local post in the DB and reset its status
        let localPostList = postOpr.localPostList()
        localPostList.forEach { localPost in
            let updatedPost = localPost
            updatedPost.status = 5 // Failed
            try? postOpr.updateLocalPost(updatedPost)
        }
    }

    func end() {
        MMILog("MomentsPublishService end")
        Self.deleteDraft()
        publishQueue.cancelAllTasks()
    }

    // MARK: - Private

    private func exitPublish(isPublish: Bool) {
        MMILog("MomentsPublishService Exit publish, isPublish: \(isPublish)")
        if isPublish {
            // Clear the draft on publish
            MomentsPublishService.deleteDraft()
        }
        clearPublish()
    }

    private func presentPhotoLibrary(enterFrom: PublishEnterFrom) {
        MMILog("MomentsPublishService Present photo library for \(enterFrom)")
        self.publishEnterFrom = enterFrom
        self.publishFromVC = topNav
        Self.presentPhotoLibrary(delegate: self, allowAddVideo: true)
    }

    private func presentCamera(enterFrom: PublishEnterFrom) {
        MMILog("MomentsPublishService Present camera for \(enterFrom)")
        self.publishEnterFrom = enterFrom
        self.publishFromVC = topNav
        Self.presentCamera(delegate: self, allowAddVideo: true)
    }

}
