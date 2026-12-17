//
//  ChatMessageBaseViewController+Observer.swift
//  MOSS
//

import MossClientCore

extension ChatMessageBaseViewController {
    func addStatusBarTapObserver() {
        NotificationCenter.default.addObserver(self, selector: #selector(handleStatusBarTap), name: NSNotification.Name.CAPHandleTapAction, object: nil)
    }

    func removeStatusBarTapObserver() {
        NotificationCenter.default.removeObserver(self, name: NSNotification.Name.CAPHandleTapAction, object: nil)
    }

    @objc private func handleStatusBarTap() {
        messageView.scrollToTop(animated: true)
    }

    func addChatObserver() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(chatDidUpserted(_:)),
            name: .ChatDidUpserted,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(chatDidUpserted(_:)),
            name: .ChatMetadataDidUpserted,
            object: nil
        )
    }

    /// Subclass could override this method to handle chat upserted notification.
    @objc func chatDidUpserted(_ notification: Notification) {}
}

extension ChatMessageBaseViewController: AppStatusListenerDelegate {
    func addAppStatusObserver() {
        appStatusListener.addDelegate(self)
    }

    func removeAppStatusObserver() {
        appStatusListener.removeDelegate(self)
    }

    func appWillResignActive() {
    }

    func appDidBecomeActive() {
        messageView.viewWillAppear()
    }

    func appDidEnterBackground() {
        // Stop voice message playback when entering the background.
        AudioPlayer.shared.stopPlayingAudio()
    }
}
