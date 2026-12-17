//
//  ShareViewModel.swift
//  MOSS
//

import Foundation

struct AttachMentProvider {
    let title: String?
    let contentText: String?
    let attachment: NSItemProvider
}

struct ShareViewModel {
    // Thumbnail of the shared image or video
    var media: [SharedMedia] = []
    // Shared file
    var fileURLs: [URL] = []
    // Shared website link
    var website: SharedWebsite?
    // Shared plain text
    var plainText: String?
}

struct SharedWebsite {
    var title: String?
    var url: URL
}

enum MediaType {
    case image
    case video
}

struct SharedMedia {
    var url: URL
    var type: MediaType
}
