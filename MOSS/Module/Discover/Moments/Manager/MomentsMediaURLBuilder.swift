//
//  MomentsMediaURLBuilder.swift
//  MOSS
//

import MossClientNet
import Foundation

enum MomentsMediaURLBuilder {
    /// Moments media paths are joined with the current network environment's domain; full URLs are used as-is.
    static func displayURL(_ url: URL?) -> URL? {
        return RemoteResourceURLBuilder.httpURL(url)
    }

    /// Prefer the standalone thumbnail; fall back to the original image.
    static func thumbnailURL(thumbnail: URL?, original: URL?) -> URL? {
        return displayURL(thumbnail ?? original)
    }

    /// Prefer the standalone thumbnail; fall back to the video cover.
    static func videoCoverURL(thumbnail: URL?, cover: URL?) -> URL? {
        return displayURL(thumbnail ?? cover)
    }
}
