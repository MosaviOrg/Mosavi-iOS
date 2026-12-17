//
//  MossApiResponse+Feedback.swift
//  MOSS
//

struct FeedbackParams: Codable {
    let content: String
    var media_urls: [String]?
}
