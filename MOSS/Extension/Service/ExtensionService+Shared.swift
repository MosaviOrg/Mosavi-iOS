//
//  ExtensionService+Shared.swift
//  MOSS
//

import Foundation

typealias ShareExtensionContentKey = String
extension ShareExtensionContentKey {
    static let images = "images"
    static let videos = "videos"
    static let filePaths = "filePaths"
    static let fileNames = "fileNames"
    static let urls = "urls"
    static let texts = "texts"
}

struct SharedExtensionConfig: Codable {
    var maxMbOfMsgImage: Int
    var maxMbOfMsgVideo: Int
    var maxMbOfMsgFile: Int
    var maxNumberOfSharedFiles: Int
}

extension ExtensionService {

    // MARK: shared data

    var sharedData: [ShareExtensionContentKey: Any]? {
        get {
            return getExtensionData(key: .sharedExtensionData)
        }
        set {
            setExtensionData(key: .sharedExtensionData, value: newValue)
        }
    }

    // MARK: config

    var sharedConfig: SharedExtensionConfig {
        get {
            return getExtensionSharedConfig()
        }
        set {
            setExtensionSharedConfig(newValue)
        }
    }

    func clearExtensionSharedConfig() {
        setExtensionData(key: .sharedExtensionConfig, value: nil)
    }

    private func setExtensionSharedConfig(_ config: SharedExtensionConfig) {
        do {
            let data = try JSONEncoder().encode(config)
            extensionService.setExtensionData(key: .sharedExtensionConfig, value: data)
        } catch {
            ExtensionELog("Failed to encode SharedExtensionConfig: \(error)")
        }
    }

    private func getExtensionSharedConfig() -> SharedExtensionConfig {
        let defaultConfig = SharedExtensionConfig(
            maxMbOfMsgImage: 50,
            maxMbOfMsgVideo: 50,
            maxMbOfMsgFile: 50,
            maxNumberOfSharedFiles: 9
        )

        guard let data: Data = extensionService.getExtensionData(key: .sharedExtensionConfig) else {
            return defaultConfig
        }
        do {
            let config = try JSONDecoder().decode(SharedExtensionConfig.self, from: data)
            return config
        } catch {
            ExtensionELog("Failed to decode SharedExtensionConfig: \(error)")
            return defaultConfig
        }
    }
}
