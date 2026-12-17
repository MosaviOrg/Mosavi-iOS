//
//  Defines.swift
//  MOSS
//

import UniformTypeIdentifiers

class Defines {
    static let fileType = UTType.fileURL.identifier
    static let imageType = UTType.image.identifier
    static let videoType = UTType.movie.identifier
    static let urlType = UTType.url.identifier
    static let textType = UTType.text.identifier
    static let plainTextType = UTType.plainText.identifier
    // Maximum length of shared text content (UTF-8 characters)
    static let MAX_TEXT_LENGTH = 3000
    // Maximum size of image thumbnails in the share UI
    static let maxImageWidth: CGFloat = 150
    static let maxImageHeight: CGFloat = 150
}

enum SharedError: Error {
    case unknown
    case userCancelled
    case emptyContent
    case fileCountOverLimit
    case fileSizeOverLimit
}
