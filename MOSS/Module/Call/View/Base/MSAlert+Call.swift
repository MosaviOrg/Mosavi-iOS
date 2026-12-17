//
//  MSAlert+Call.swift
//  MOSS
//

import MossClientUI
import Foundation
import MossKit
import UIKit

extension MSAlert {
    /// Shows the peer version-incompatible prompt on the call waiting page.
    /// - Parameter handler: The session end action after the user confirms.
    static func showCallVersionIncompatibleAlert(handler: @escaping () -> Void) {
        // The title, body and buttons of this fixed business scenario all use the client's localized text.
        showSingleAlert(
            title: "call_version_incompatible_dialog_title".localized,
            message: "call_version_incompatible_dialog_desc".localized,
            actionTitle: "universal_i_got_it_button".localized,
            handler: handler
        )
    }

    /// Shows the prompt that some members of a group call cannot join due to version incompatibility.
    /// The group call continues to be created or invited, and the confirm button only closes the dialog.
    static func showGroupPartialVersionIncompatibleAlert() {
        // Partial incompatibility belongs to a successful response; the title and body both use the client's existing localized text.
        showSingleAlert(
            title: "call_group_partial_incompatible_dialog_title".localized,
            message: "call_group_partial_incompatible_dialog_desc".localized,
            actionTitle: "universal_i_got_it_button".localized
        )
    }

    /// Shows the prompt that all selected members of a group call cannot join due to version incompatibility.
    /// - Parameter handler: Optional wrap-up action after the user confirms; when not passed for an in-room invitation, only the dialog is closed.
    static func showGroupAllVersionIncompatibleAlert(handler: (() -> Void)? = nil) {
        // The title, body and buttons of this fixed business scenario all use the client's localized text.
        showSingleAlert(
            title: "call_group_all_incompatible_dialog_title".localized,
            message: "call_group_all_incompatible_dialog_desc".localized,
            actionTitle: "universal_i_got_it_button".localized,
            handler: handler
        )
    }

    /// Shows a prompt in the current call window; when there is no call window, uses the App main window's page.
    /// - Parameter title: Prompt text that is already localized or formatted; display style and duration follow a normal Toast.
    static func showCallToast(title: String) {
        // Read the window at the time of actual display, to avoid a background callback capturing early a call window that has been hung up or replaced.
        guard Thread.isMainThread else {
            DispatchQueue.main.async {
                showCallToast(title: title)
            }
            return
        }

        // The main window also limits the Scene scope, and serves as the page source when there is no call window.
        let mainWindow = UIApplication.mainWindow()
        guard let callWindow = resolveCallToastWindow(mainWindow: mainWindow) else {
            showToast(from: mainWindow?.rootViewController, title: title)
            return
        }

        // Full screen and the small window share one screen-sized window; attaching to the window keeps it visible after the page is hidden.
        // The incoming call popup may have no rootViewController, so the host cannot be specified indirectly through a source controller.
        let configuration = MSAlertConfiguration.default()
            .setHostWindow(callWindow)
            .setTapToDismiss(true)
            .setTitle(title)
        let alert = MSAlert(with: configuration)
        alert.presentAlert()
    }

    /// Finds the topmost window currently showing call content; the caller must run on the main thread.
    /// - Parameter mainWindow: The App main window, used to limit the owning Scene; when no Scene is associated, no call window is searched.
    /// - Returns: A visible call window that still has currentView mounted; nil when there is no valid candidate.
    private static func resolveCallToastWindow(mainWindow: UIWindow?) -> CallingFloatWindow? {
        // Do not search across Scenes, to avoid showing the prompt in another scene; when the owning Scene cannot be determined, leave it to the normal Toast fallback.
        guard let windows = mainWindow?.windowScene?.windows else { return nil }
        // Hold the candidate only within this call, and do not cache windows, to avoid the next call reusing an old host.
        var selectedWindow: CallingFloatWindow?
        for case let window as CallingFloatWindow in windows {
            // On cleanup currentView is detached or removed from the hierarchy; a visible window alone is not enough to prove a call page still exists.
            guard !window.isHidden, window.alpha > 0,
                  let currentView = window.currentView,
                  !currentView.isHidden, currentView.alpha > 0,
                  currentView.window === window else {
                continue
            }
            // Prefer the higher level; at the same level, let a later candidate in the window collection replace an earlier one.
            if let selectedWindow, selectedWindow.windowLevel > window.windowLevel {
                continue
            }
            selectedWindow = window
        }
        return selectedWindow
    }

    /// Prompts that creating the call failed.
    static func callCreateFailed() {
        showCallToast(title: "video_call_toast_failed_to_create_call".localized)
    }

    /// Prompts that this answer request of the callee failed, for the user to retry manually.
    static func callAcceptFailed() {
        // Service error, please try again later
        showCallToast(title: "universal_service_error_retry_later_toast".localized)
    }

    /// Prompts that the call feature is currently unavailable.
    static func callingFeatureBlock() {
        showCallToast(title: "video_call_toast_feature_block".localized)
    }

    /// Prompts that there is already a call, so another call cannot be started.
    static func callingNewBlock() {
        showCallToast(title: "video_call_toast_new_call_block".localized)
    }

    /// Prompts that the caller's call was not answered this time.
    static func callToastNoAnwser() {
        showCallToast(title: "video_call_toast_no_answer".localized)
    }

    /// Prompts that a call is currently in progress.
    static func callToastOnCall() {
        showCallToast(title: "video_call_toast_on_call_block".localized)
    }

    /// Prompts that the current call has connected for the first time.
    static func callToastConnected() {
        showCallToast(title: "video_call_toast_caller_connected".localized)
    }

    /// Prompts that this incoming call of the callee has become a missed call.
    static func callToastMissed() {
        showCallToast(title: "message_tag_missed_call".localized)
    }

    /// Prompts that the current device does not support call operations.
    static func callToastDeviceBlock() {
        showCallToast(title: "video_call_toast_device_block".localized)
    }
}
