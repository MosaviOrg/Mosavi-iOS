//
//  ChatMessageBaseViewController+Preview.swift
//  MOSS
//

import MossClientUI
import JXPhotoBrowser
import MossClientDB
import MossKit

extension ChatMessageBaseViewController {

    // MARK: - Content Preview

    func openContentPreviewer(model: MessageModel) {
        guard let entity = MessageOpr.shared.find(id: model.messageID) else {
            return
        }
        chatBar.cancelFirstResponder()
        let contentPreviewer = MessageTeamContentPreviewer(entity: entity)
        contentPreviewer.showInView(view: UIApplication.mainWindow() ?? self.view)
    }

    // MARK: - Text Preview

    func openTextPreviewer(model: MessageModel) {
        guard let textModel = model as? MessageTextModel else {
            return
        }
        if textModel.eventIntegrity == true {
            guard let attrText = textModel.attrText else {
                return
            }
            chatBar.cancelFirstResponder()
            let textPreviewVC = ChatTextPreviewView(attrText: attrText)
            if let chatService {
                textPreviewVC.linkTapHandler = { url in
                    chatService.handleShareLinkTap(url: url)
                }
            }
            // Attach to the controller's view hierarchy so the native edit menu can find the ViewController used to present it.
            textPreviewVC.showInView(view: navigationController?.view ?? view)
            return
        }
        // event not integrity, download event
        let loadingView = MSAlert.loadingToast(from: self)
        loadingView.presentAlert()
        Task { [self] in
            let success = await textModel.downloadEvent()
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
                guard let self else { return }
                loadingView.dismissAlert()
                if success == true {
                    openTextPreviewer(model: model)
                } else {
                    MSAlert.showNetworkErrorToast()
                }
            }
        }
    }

    // MARK: - Media Preview

    /// Opens the chat image/video preview and positions it on the media the user tapped.
    func openPhotoBrowser(cell: ChatMessageBaseCell, model: MessageModel, silentPlay: Bool = false) {
        let mediaHistoryLoader: ChatMediaHistoryLoader
        if model.isQuote {
            mediaHistoryLoader = ChatMediaHistoryLoader(snapshot: model)
        } else {
            guard let manager else { return }
            mediaHistoryLoader = ChatMediaHistoryLoader(
                chatID: manager.chatId,
                chatType: manager.chatType,
                initialMessages: manager.data,
                loadStrategy: .page(limit: 20)
            )
        }
        let config = ChatMediaPreviewViewController.Configuration(
            selectedMessageID: model.messageID,
            silentPlay: silentPlay,
            showsAllButton: !model.isQuote,
            mediaHistoryLoader: mediaHistoryLoader
        )
        guard let browser = ChatMediaPreviewViewController(config: config) else { return }
        configureMediaTransition(
            for: browser,
            initialCell: cell,
            initialMessageID: model.messageID
        )
        browser.show(method: .push(inNC: navigationController))
    }

    // MARK: - File Preview

    func fileCellDidTapped(model: MessageModel) {
        guard let fileModel = model as? MessageFileModel else {
            return
        }

        if fileModel.needDownload {
            fileModel.downloadFile()
            return
        }

        // File already downloaded, refresh file cell and open preview
        fileModel.finishDownload(error: nil)
        let fileName = fileModel.fileName
        var fileURL: URL?
        if fileModel.localFileExists {
            fileURL = fileModel.localPathURL
        } else if fileModel.fileCacheExists {
            fileURL = fileModel.fileCacheURL
        }

        let filePreviewVC = FilePreviewViewController(fileName: fileName, fileURL: fileURL)
        navigationController?.pushViewController(filePreviewVC, animated: true)
    }
}

private extension ChatMessageBaseViewController {

    /// Configures the zoom transition for media preview and dynamically resolves the corresponding message cell from the current preview page.
    func configureMediaTransition(
        for browser: ChatMediaPreviewViewController,
        initialCell: ChatMessageBaseCell,
        initialMessageID: String
    ) {
        browser.transitionAnimator = JXPhotoBrowserZoomAnimator(
            previousView: { [weak self, weak browser, weak initialCell] index in
                guard let self,
                      let mediaModel = browser?.mediaData.value(of: index) else {
                    return nil
                }
                return mediaTransitionView(
                    for: mediaModel,
                    initialCell: initialCell,
                    initialMessageID: initialMessageID
                )
            }
        )
    }

    /// Gets the transition view for the given media; when no visible cell is found, only falls back to the cell that was first tapped.
    func mediaTransitionView(
        for model: MessageModel,
        initialCell: ChatMessageBaseCell?,
        initialMessageID: String
    ) -> UIView? {
        if model.isQuote {
            guard model.messageID == initialMessageID, let initialCell else {
                return nil
            }
            return mediaTransitionView(in: initialCell)
        }
        if let transitionView = visibleMediaTransitionView(messageID: model.messageID) {
            return transitionView
        }
        guard model.messageID == initialMessageID, let initialCell else {
            return nil
        }
        return mediaTransitionView(in: initialCell)
    }

    /// Finds the image or video view for the given message among the currently visible message cells in the chat list.
    func visibleMediaTransitionView(messageID: String) -> UIView? {
        let visibleCell = messageView.tableView.visibleCells
            .compactMap { $0 as? ChatMessageBaseCell }
            .first { $0.cellModel?.messageID == messageID }
        guard let visibleCell else {
            return nil
        }
        return mediaTransitionView(in: visibleCell)
    }

    /// Returns the content view that actually takes part in the zoom transition in an image or video message cell.
    func mediaTransitionView(in cell: ChatMessageBaseCell) -> UIView? {
        if let imageCell = cell as? ChatMessageImageCell {
            return imageCell.msgImageView
        } else if let videoCell = cell as? ChatMessageVideoCell {
            return videoCell.coverImageView
        }
        return nil
    }
}
