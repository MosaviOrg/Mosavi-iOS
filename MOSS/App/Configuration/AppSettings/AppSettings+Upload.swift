//
//  AppSettings+Upload.swift
//  MOSS
//

extension AppSettings {
    struct Upload {
        /// Chunk size for chunked uploads, in MB
        static var chunkSizeMB: Decimal {
            return remoteConfig(.upload).value("upload_chunk_size") ?? 5
        }
        /// Chunk size for chunked video uploads, in MB
        static var chunkSizeMBForVideo: Decimal {
            return remoteConfig(.upload).value("upload_chunk_size_for_video") ?? 1
        }
        /// Maximum concurrent uploads for a single chunked file (i.e. how many chunks upload at once)
        static var chunkUploadConcurrentCountPerFile: Int {
            return remoteConfig(.upload).value("upload_concurrent_chunk_upload_per_file") ?? 5
        }
        /// Concurrency of chunked uploads, i.e. how many files may upload in chunks at the same time
        static var chunkUploadConcurrentCount: Int {
            return remoteConfig(.upload).value("upload_chunk_concurrent_count") ?? 1
        }
        /// Concurrency of regular uploads
        static var normalUploadConcurrentCount: Int {
            return remoteConfig(.upload).value("upload_normal_concurrent_count") ?? 3
        }

        // MARK: - Computed Properties

        /// Chunk size for chunked uploads, in bytes
        static var chunkSize: UInt64 {
            let v = chunkSizeMB * 1024 * 1024
            return UInt64(truncating: v as NSNumber)
        }
        /// Chunk size for chunked video uploads, in bytes
        static var chunkSizeForVideo: UInt64 {
            let v = chunkSizeMBForVideo * 1024 * 1024
            return UInt64(truncating: v as NSNumber)
        }
    }
}
