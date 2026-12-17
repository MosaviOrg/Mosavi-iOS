//
//  CallingMainControlAutoHideController.swift
//  MOSS
//

import UIKit

/// Manages showing, auto-hiding and tap timing of the operation layer on the DM call full-screen page.
final class CallingMainControlAutoHideController: NSObject {
    /// The call main view that receives full-page taps.
    private weak var containerView: UIView?
    /// The top navigation area that needs to hide with the operation layer.
    private weak var navigationBar: UIView?
    /// The bottom button area that needs to hide with the operation layer.
    private weak var controlView: UIView?
    /// Whether the page has entered the call page after connecting.
    private var isCalling = false
    /// Whether the current full-screen page allows operation layer auto-hide.
    private var isActive = false
    /// Whether the current main picture has a usable video track.
    private var hasMainVideo = false
    /// The delayed task currently waiting to auto-hide.
    private var autoHideWorkItem: DispatchWorkItem?
    /// Used to invalidate callbacks that were cancelled but arrive late, to avoid changing the new display state.
    private var autoHideToken = UUID()

    /// Binds the call main view and the top and bottom operation layers to control.
    init(containerView: UIView, navigationBar: UIView, controlView: UIView) {
        self.containerView = containerView
        self.navigationBar = navigationBar
        self.controlView = controlView
        super.init()
        setupPageTapGestureRecognizer()
    }

    deinit {
        cancelAutoHideTask()
    }

    /// Turns off auto-hide when entering the waiting page, ensuring operations are always available before connecting.
    func beginWaiting() {
        isCalling = false
        stop()
    }

    /// When the call connects, first shows the full operation layer, then starts timing according to the current conditions.
    func beginCalling() {
        isCalling = true
        setControlLayerVisible(true, animated: false)
        restartAutoHideTask()
    }

    /// When switching between full screen and popup, syncs the activation state of the auto-hide feature.
    func setActive(_ active: Bool) {
        isActive = active
        // When restoring full screen or pausing the feature, first restore the operation layer, to avoid keeping the hidden state during the popup.
        setControlLayerVisible(true, animated: false)
        restartAutoHideTask()
    }

    /// When main picture video goes from none to some or some to none, resets the operation layer and timing.
    func updateMainVideoAvailability(_ hasMainVideo: Bool) {
        guard self.hasMainVideo != hasMainVideo else {
            return
        }
        self.hasMainVideo = hasMainVideo
        // When the track changes, show the currently available operations, and a new video picture starts timing from a full 5 seconds.
        setControlLayerVisible(true, animated: isCalling)
        restartAutoHideTask()
    }

    /// When the page is cleaned up or moves to a popup, stops timing and invalidates all late callbacks.
    func stop() {
        isActive = false
        cancelAutoHideTask()
        setControlLayerVisible(true, animated: false)
    }

    // MARK: - Action

    /// Records any tap within the page: restores the operation layer and restarts timing according to the current conditions.
    @objc private func handlePageTap() {
        guard isCalling else {
            return
        }
        setControlLayerVisible(true, animated: true)
        restartAutoHideTask()
    }

    // MARK: - Timer

    /// After cancelling the old task, starts new timing only when connected, full screen is active and the main picture has video.
    private func restartAutoHideTask() {
        cancelAutoHideTask()
        guard isCalling, isActive, hasMainVideo else {
            return
        }

        let token = UUID()
        autoHideToken = token
        let workItem = DispatchWorkItem { [weak self] in
            guard let self, self.autoHideToken == token else {
                return
            }
            self.autoHideWorkItem = nil
            self.setControlLayerVisible(false, animated: true)
        }
        autoHideWorkItem = workItem
        DispatchQueue.main.asyncAfter(
            deadline: .now() + ChatCallBaseUI.Control.autoHideDelay,
            execute: workItem
        )
    }

    /// Cancels the current delayed task, and updates the token to prevent late callbacks from running.
    private func cancelAutoHideTask() {
        autoHideWorkItem?.cancel()
        autoHideWorkItem = nil
        autoHideToken = UUID()
    }

    // MARK: - UI

    /// Adds a full-page tap gesture, without cancelling the original tap events of buttons and the thumbnail.
    private func setupPageTapGestureRecognizer() {
        let gestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(handlePageTap))
        gestureRecognizer.cancelsTouchesInView = false
        gestureRecognizer.delegate = self
        containerView?.addGestureRecognizer(gestureRecognizer)
    }

    /// Only changes the alpha and interactivity of the top and bottom operation layers, without changing the video layout.
    private func setControlLayerVisible(_ visible: Bool, animated: Bool) {
        navigationBar?.isUserInteractionEnabled = visible
        controlView?.isUserInteractionEnabled = visible
        navigationBar?.accessibilityElementsHidden = !visible
        controlView?.accessibilityElementsHidden = !visible

        let animations = { [weak self] in
            self?.navigationBar?.alpha = visible ? 1.0 : 0.0
            self?.controlView?.alpha = visible ? 1.0 : 0.0
        }
        guard animated else {
            navigationBar?.layer.removeAllAnimations()
            controlView?.layer.removeAllAnimations()
            animations()
            return
        }
        UIView.animate(
            withDuration: ChatCallBaseUI.Control.fadeAnimationDuration,
            delay: 0,
            options: [.allowUserInteraction, .beginFromCurrentState],
            animations: animations
        )
    }
}

extension CallingMainControlAutoHideController: UIGestureRecognizerDelegate {
    /// The full-page tap and the thumbnail's internal gesture are recognized simultaneously, so timing is also reset when swapping pictures.
    func gestureRecognizer(
        _ gestureRecognizer: UIGestureRecognizer,
        shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer
    ) -> Bool {
        true
    }
}
