//
//  AppDelegate+Network.swift
//  MOSS
//

import Foundation
import MossClientNet
import MossNostrKit
import Moya

// MARK: - Environment Configuration

extension AppDelegate {
    /// Injects the app's network and gateway runtime configuration.
    func configureNetworkEnvironment() {
        configureAPIEnvironment()
        configureGatewayEnvironment()
    }

    private func configureAPIEnvironment() {
        var additionalPlugins: [PluginType] = []
#if DEBUG
        additionalPlugins.append(LogPlugin())
#endif

        let configuration = NetworkEnvironment.Configuration(
            additionalPlugins: additionalPlugins
        )
        NetworkEnvironment.configure(delegate: self, configuration: configuration)
    }

    private func configureGatewayEnvironment() {
        let configuration = GatewayEnvironment.Configuration(
            pingInterval: AppSettings.App.socketPingTime,
            reconnectInterval: AppSettings.App.socketReconnectTime
        )
        GatewayEnvironment.configure(configuration: configuration)
    }
}

// MARK: - NetworkEnvironmentDelegate

extension AppDelegate: NetworkEnvironmentDelegate {
    // MARK: - Runtime Configuration

    var networkEnvironmentApiEncryptEnabled: Bool {
        AppSettings.App.apiEncryptEnabled
    }

    var currentKeyPair: KeyPair? {
        AccountServiceInstance()?.keyPair
    }

    var userAgent: String {
        AppUserAgent.value
    }

    var deviceID: String {
        AppTool.deviceID
    }

    // MARK: - Endpoint

    var baseURL: String {
        AppConfig.shared.baseURL
    }

    var chatCallURL: String {
        AppConfig.shared.chatCallURL
    }

    var defaultRelayURLs: [String] {
        AppConfig.shared.defaultRelayURLs
    }

    // MARK: - Credential

    var apiKey: String {
        AppConfig.shared.apiKey
    }

    var encryptedFileSalt: String? {
        AppConfig.shared.encryptedFileSalt
    }
}
