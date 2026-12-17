//
//  AppDelegate+Upload.swift
//  MOSS
//

import Foundation
import MossClientNet
import MossKit

// MARK: - Environment

extension AppDelegate {
    /// The app only injects upload parameters.
    func configureFileUploadEnvironment() {
        FileUploadEnvironment.configure(
            configuration: FileUploadEnvironment.Configuration(
                videoCryptoChunkSize: AppSettings.Upload.chunkSizeForVideo,
                uploadPartSize: AppSettings.Upload.chunkSize,
                normalUploadConcurrentCount: AppSettings.Upload.normalUploadConcurrentCount,
                chunkedUploadConcurrentCount: AppSettings.Upload.chunkUploadConcurrentCount,
                multipartConcurrentCountPerFile: AppSettings.Upload.chunkUploadConcurrentCountPerFile
            )
        )
    }
}
