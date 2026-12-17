//
//  ChatMessageBaseCell+BurnAfterRead.swift
//  MOSS
//

import Lottie

extension ChatMessageBaseCell {
    /// Updates the burn-after-reading (BAR) countdown UI.
    internal func updateBARCountdown() {
        guard let cellModel = cellModel,
              cellModel.sendStatus == .success,
              cellModel.isBARMessage,
              let ttl = cellModel.ttl,
              let burnAt = cellModel.caculateBurnAt() else {
            endCustomCountdown()
            return
        }

        let now = Int64(AppDelegate.currentTimestamp)
        if burnAt <= now {
            // Already expired.
            endCustomCountdown()
            // Call the read-message API.
            cellModel.readMessage()
            delegate?.barMessageDidExpired(messageID: cellModel.messageID)
        } else {
            // Decide whether to start the BAR countdown.
            if cellModel.shouldStartBurn {
                // Calculate progress.
                let progress = CGFloat(burnAt - now) / CGFloat(ttl)
                startCustomCountdown(ttl: ttl, startProgress: 1 - progress)
                // Call the read-message API.
                cellModel.readMessage()
            } else {
                // For BAR messages that should not start a countdown, set the countdown to 0 and pause the animation.
                endCustomCountdown(hideView: false)
            }
        }
    }

    /// Shows or hides the burn-after-reading countdown view.
    /// Subclass can override this method to customize the behavior
    @objc func hideBARCountdown(isHidden: Bool) {
        countDownView.isHidden = isHidden
    }

    /// After a delay, checks whether the cell is visible on screen and, if so, calls the read-message method.
    private func readMessageIfOnScreen(messageID: String, burnAt: Int64) {
        // When the tableView first renders, it renders the top cells first and then scrolls to the bottom cells.
        // The bottom cells are the ones that actually need their countdown updated.
        // So wait 0.25s before checking whether the cell is on screen, to skip the top cells rendered at the start.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) { [weak self] in
            guard let self else { return }
            if delegate?.messageCellIsVisibleOnScreen(cell: self) == true {
                cellModel?.readMessage()
            }
        }
    }

    private func endCustomCountdown(hideView: Bool = true) {
        countDownView.stop()
        hideBARCountdown(isHidden: hideView)
    }

    /// Sets up the countdown animation.
    /// - Parameters:
    ///   - totalDuration: Total duration in seconds.
    ///   - startProgress: Progress to start playing from, in the range 0.0 to 1.0.
    private func startCustomCountdown(ttl totalDuration: Int, startProgress: CGFloat = 0) {
        guard let messageID = cellModel?.messageID else {
            return
        }
        // Calculate the required animation speed.
        let originalDuration = countDownView.animation?.duration ?? 1.0
        let speedFactor = originalDuration / TimeInterval(totalDuration)

        countDownView.animationSpeed = CGFloat(speedFactor)

        // Play from the given position to the end.
        countDownView.play(
            fromProgress: startProgress,
            toProgress: 1.0,
            loopMode: .playOnce
        ) { [weak self] completed in
            // completed == true means the animation finished normally.
            // completed == false means the animation was interrupted.
            guard let self, completed else { return }
            // Animation completion means the countdown has ended; delete the message.
            ChatILog("Burn after read countdown ended for messageID: \(messageID)")
            delegate?.barMessageCountDownDidEnd(messageID: messageID)
        }
        hideBARCountdown(isHidden: false)
    }
}
