//
//  FeedbackService.swift
//  MOSS
//

import MossClientCore
import Foundation
import MossClientNet
import MossNostrKit

class FeedbackService {

    func isValidFeedback(_ string: String) -> Bool {
        return !string.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    func uploadAsset(_ fileURL: URL) async -> URL? {
        do {
            // Feedback attachments store the full HTTP URL; the service layer only returns the upload API path.
            let uploadResult = try await FileUploadService.shared.upload(
                fileURL: fileURL,
                executionKind: .singleAsset,
                encryption: .plain
            )
            return RemoteResourceURLBuilder.httpURL(URL(string: uploadResult.downloadPath))
        } catch {
            MSLogger.error("Feedback service uploading file error: \(error)")
            return nil
        }
    }

    func sendFeedback(
        keyPair: KeyPair,
        content: String,
        uploadedFileURL: URL?
    ) async throws {
        // Convert remote URL to Base64 before sending feedback params.
        var mediaURLs: [String] = []
        if let encodedURl = uploadedFileURL?.absoluteString.base64Encoded {
            mediaURLs = [encodedURl]
        }
        let params = FeedbackParams(content: content, media_urls: mediaURLs)

        // send feedback
        let apiService = MossApiService(keyPair: keyPair)
        try await apiService.feedback(params: params)
    }
}
