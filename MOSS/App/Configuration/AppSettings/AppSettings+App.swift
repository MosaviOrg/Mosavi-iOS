//
//  AppSettings+App.swift
//  MOSS
//

extension AppSettings {
    struct App {
        /// How events are fetched; value is "api" or "relay"
        static var eventFetchMode: String {
            return remoteConfig(.app).value("event_fetch_mode") ?? "api"
        }
        /// wss ping interval, in seconds
        static var socketPingTime: Double {
            return remoteConfig(.app).value("socket_ping_schedule_time") ?? 30.0
        }
        /// wss reconnect interval, in seconds
        static var socketReconnectTime: Double {
            return remoteConfig(.app).value("socket_reconnect_schedule_time") ?? 2.0
        }
        /// Whether API requests are encrypted
        static var apiEncryptEnabled: Bool {
            return remoteConfig(.app).value("api_encrypt_enabled") ?? true
        }
    }

    struct Web {
        /// For URLs with certain path extensions, open them directly in the browser
        static var externalPathExtensions: [String] {
            let extensions = remoteConfig(.web).value("external_path_extensions") ?? [""]
            return extensions.map { $0.lowercased() }
        }
    }
}
