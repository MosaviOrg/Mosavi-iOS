//
//  FileLogoView+Type.swift
//  MOSS
//

extension FileLogoView {
    enum FileType {
        case universal  // Generic file
        case text       // Text file
        case pdf        // PDF file
        case image      // Image file
        case video      // Video file
        case audio      // Audio file
        case word       // Word file
        case ppt        // PPT file
        case zip        // Archive file

        var image: UIImage {
            switch self {
            case .universal:
                return .fileLogoUniversal
            case .text:
                return .fileLogoText
            case .pdf:
                return .fileLogoPdf
            case .image:
                return .fileLogoPhoto
            case .video:
                return .fileLogoVideo
            case .audio:
                return .fileLogoAudio
            case .word:
                return .fileLogoWord
            case .ppt:
                return .fileLogoPpt
            case .zip:
                return .fileLogoZip
            }
        }

        var backImage: UIImage {
            switch self {
            case .universal:
                return .fileLogoBackGreen
            case .text, .image, .video, .audio:
                return .fileLogoBackGray
            case .pdf:
                return .fileLogoBackRed
            case .word:
                return .fileLogoBackBlue
            case .ppt:
                return .fileLogoBackOrange
            case .zip:
                return .fileLogoBackYellow
            }
        }

        init(for name: String) {
            let ext = (name as NSString).pathExtension.lowercased()

            switch ext {
            case "txt", "md", "rtf":
                self = .text
            case "pdf":
                self = .pdf
            case "png", "jpg", "jpeg", "gif", "webp", "heic", "heif", "tiff", "bmp":
                self = .image
            case "mp4", "mov", "m4v", "avi", "mkv", "flv", "webm":
                self = .video
            case "mp3", "aac", "wav", "flac", "m4a", "ogg", "amr":
                self = .audio
            case "doc", "docx":
                self = .word
            case "ppt", "pptx":
                self = .ppt
            case "zip", "rar", "7z", "tar", "gz":
                self = .zip
            default:
                self = .universal
            }
        }
    }
}
