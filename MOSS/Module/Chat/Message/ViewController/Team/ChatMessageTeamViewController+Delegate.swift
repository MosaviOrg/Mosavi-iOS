//
//  ChatMessageTeamViewController+Delegate.swift
//  MOSS
//

import MossKit
import MossClientUI
import MossClientNet

extension ChatMessageTeamViewController: ChatBarTeamViewDelegate {
    /// Tap on the feedback button in the team chat.
    func presentFeedbackViewController() {
        guard let feedbackVC = SettingsFeedbackViewController() else {
            return
        }
        let navController = UINavigationController(rootViewController: feedbackVC)

        navController.modalPresentationStyle = .fullScreen
        navigationController?.present(navController, animated: true)
    }

    /// Tap on the Q&A button in the team chat.
    func clickQaButton() {
        let lang = SettingsServiceInstance.appLanguage
        let baseUrl = NetworkTool.baseUrl
        let qaURL = "\(baseUrl)/QA/\(lang)"

        let configuration = WebViewManagerConfiguration(
            fromViewController: Responder.topViewController,
            urlString: qaURL
        )
        let manager = WebViewManager(with: configuration)
        manager.presentWebView()
    }
}
