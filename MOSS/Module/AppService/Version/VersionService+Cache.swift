//
//  VersionService+Cache.swift
//  MOSS
//

import MossKit

/// Version prompt count cache
private let VERSION_NOTICE_TIMES_CACHE_NAME = "version_notice_times_cache_name"

/// Device-level last version cache, added in 1.8.0
private let LAST_DEVICE_VERSION_CACHE_NAME = "last_device_version_cache_name"

/// User-level last version cache, added in 1.5.2
private let LAST_VERSION_CACHE_NAME = "last_version_cache_name"

/// User-level app version last used
/// - Key is user pubkey hex string
/// - Value is version string, like "1.5.0"
typealias LastVersionRecorder = [String: String]

extension VersionService {

    // MARK: - version notice

    typealias VersionTimes = [String: Int]

    func setVersionTimes(version: String, times: Int) {
        let versionTimes = [version: times]
        if let data = try? JSONEncoder().encode(versionTimes) {
            KeyValueCache.shared.setObject(data, forKey: VERSION_NOTICE_TIMES_CACHE_NAME)
        }
    }

    func getVersionTimes() -> VersionTimes {
        guard let data = KeyValueCache.shared.data(forKey: VERSION_NOTICE_TIMES_CACHE_NAME) else {
            return [:]
        }
        if let value = try? JSONDecoder().decode(VersionTimes.self, from: data) {
            return value
        } else {
            return [:]
        }
    }

    func resetVersionTimes() {
        setVersionTimes(version: "0.0.0", times: 0)
    }

    // MARK: - Device Last Version Added in 1.8.0

    var lastDeviceVersion: String? {
        let cache = KeyValueCache.shared.string(forKey: LAST_DEVICE_VERSION_CACHE_NAME)
        return cache
    }

    func updateLastDeviceVersionToCurrent() {
        let appVersion = UIApplication.versionName() ?? "0.0.0"
        KeyValueCache.shared.setObject(appVersion, forKey: LAST_DEVICE_VERSION_CACHE_NAME)
    }

    // MARK: - User Last Version

    func getLastVersion(for pubkey: String) -> String? {
        let cache = lastVersionCache
        return cache[pubkey]
    }

    func updateLastVersionToCurrent(for pubkey: String) {
        let appVersion = UIApplication.versionName() ?? "0.0.0"
        var cache = lastVersionCache
        cache[pubkey] = appVersion
        KeyValueCache.shared.setObject(cache, forKey: LAST_VERSION_CACHE_NAME)
    }

    func clearLastVersion(for pubkey: String) {
        var cache = lastVersionCache
        cache[pubkey] = nil
        KeyValueCache.shared.setObject(cache, forKey: LAST_VERSION_CACHE_NAME)
    }

    private var lastVersionCache: LastVersionRecorder {
        let data = KeyValueCache.shared.dictionary(forKey: LAST_VERSION_CACHE_NAME)
        guard let cache = data as? LastVersionRecorder else {
            return [:]
        }
        return cache
    }
}
