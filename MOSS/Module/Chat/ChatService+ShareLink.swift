//
//  ChatService+ShareLink.swift
//  MOSS
//

import MossClientUI
import MossClientNet

import MossClientDB
import Foundation
import MossKit

private struct ShareLinkHandleResult {
    let isHandled: Bool
    let fallbackError: Error?

    static let handled = ShareLinkHandleResult(isHandled: true, fallbackError: nil)

    static func fallback(error: Error? = nil) -> ShareLinkHandleResult {
        ShareLinkHandleResult(isHandled: false, fallbackError: error)
    }
}

extension ChatService {
    @MainActor
    func handleShareLinkTap(url: URL) {
        guard canHandleShareLink(url: url) else {
            openWebView(url: url)
            return
        }

        Task { @MainActor in
            let loadingView = Responder.topViewController.map {
                MSAlert.loadingToast(from: $0)
            }
            loadingView?.presentAlert()
            let result = await handleShareLinkResult(url: url)
            loadingView?.dismissAlert()
            if !result.isHandled {
                openWebView(url: url) { [fallbackError = result.fallbackError] in
                    fallbackError?.showApiErrorToast()
                }
            }
        }
    }
}

private extension ChatService {

    func canHandleShareLink(url: URL) -> Bool {
        guard parseShareLinkCode(url: url) != nil else {
            return false
        }
        return true
    }

    @MainActor
    func handleShareLinkResult(url: URL) async -> ShareLinkHandleResult {
        guard let linkCode = parseShareLinkCode(url: url) else {
            return .fallback()
        }
        return await previewAndOpenShareLink(linkCode: linkCode)
    }

    @MainActor
    func openWebView(url: URL, completion: (() -> Void)? = nil) {
        var configuration = WebViewManagerConfiguration(
            fromViewController: Responder.topViewController,
            urlString: url.absoluteString
        )
        configuration.completion = completion
        let manager = WebViewManager(with: configuration)
        manager.presentWebView()
    }

    func parseShareLinkCode(url: URL) -> String? {
        let urlString = url.absoluteString.trimmed
        guard !urlString.isEmpty else {
            return nil
        }

        for domain in AppSettings.Chat.shareLinkDomains {
            let normalizedDomain = domain.trimmed.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
            guard !normalizedDomain.isEmpty,
                  urlString.hasPrefix("\(normalizedDomain)/")
            else {
                continue
            }

            let suffix = String(urlString.dropFirst(normalizedDomain.count))
            guard let components = URLComponents(string: suffix) else {
                return nil
            }
            let pathComponents = components.path.split(separator: "/").map(String.init)
            guard pathComponents.first == "channel",
                  let linkCode = pathComponents.dropFirst().first?.trimmed,
                  !linkCode.isEmpty
            else {
                return nil
            }
            return linkCode
        }
        return nil
    }

    @MainActor
    func previewAndOpenShareLink(linkCode: String) async -> ShareLinkHandleResult {
        guard let keypair = AccountServiceInstance()?.keyPair else {
            return .fallback()
        }
        do {
            let apiService = MossApiService(keyPair: keypair)
            let params = LinkPreviewByCodeRequestParams(linkCode: linkCode)
            let preview = try await apiService.previewByLinkCode(params: params)
            switch preview.metadata {
            case .channel(let metadata):
                openChannelPreview(metadata)
                return .handled
            case .group:
                // swiftlint:disable:next todo
                // TODO: Group link preview will be handled after group metadata schema is wired.
                return .fallback()
            }
        } catch {
            ChatELog("Failed to preview share link: \(error)")
            return .fallback(error: error)
        }
    }

    @MainActor
    func openChannelPreview(_ metadata: ChannelApiMetadata) {
        let channelId = metadata.channelId
        if ChatOpr.shared.find(id: channelId) != nil,
           ChannelMemberOpr.shared.findSelf(channelId: channelId) != nil {
            let config = PushMessageConfiguration(chatId: channelId)
            pushChatMessage(config: config)
            return
        }

        let config = ChannelApplyViewController.Configuration(
            channelId: channelId,
            avatarURL: metadata.avatarURL,
            name: metadata.name,
            memberCount: metadata.memberCount,
            introduction: metadata.description
        )
        let applyVC = ChannelApplyViewController(config: config)
        topNavigationController?.pushViewController(applyVC, animated: true)
    }
}
