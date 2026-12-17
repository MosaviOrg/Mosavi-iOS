//
//  ForwardSharedData.swift
//  MOSS
//

/// Content of a single message
enum ForwardSharedItem {
    case text(String)
    case url(URL)
    case image(Image)
    case video(Video)
    case file(File)
    case contact(String)
    case groupShare(MessageGroupCard)
    case channelShare(MessageChannelCard)

    enum File {
        case local(url: URL, name: String)
        case remote(url: URL, name: String, size: Int64)
        case encryptedRemote(EncryptedFile)
    }
    enum Image {
        case local(url: URL)
        case remote(url: URL, size: CGSize)
        case encryptedRemote(EncryptedImage)
    }
    enum Video {
        case local(url: URL)
        case remote(url: URL, size: CGSize, duration: Int, cover: URL?)
        case encryptedRemote(EncryptedVideo)
    }

    /// Encrypted media forwarding reuses the remote ciphertext resource; fileKey must be kept when sending.
    struct EncryptedImage {
        let plaintext: String
        let fileKey: String
        let thumbnail: String?
        let size: CGSize
    }

    /// The encrypted video cover and the main video share the same fileKey.
    struct EncryptedVideo {
        let plaintext: String
        let fileKey: String
        let thumbnail: String?
        let size: CGSize
        let duration: Int
    }

    /// Encrypted files are not downloaded during the forward preview.
    struct EncryptedFile {
        let plaintext: String
        let fileKey: String
        let name: String
        let size: Int64
    }
}

/// Overall data of one forward: an ordered list of messages
struct ForwardSharedData {

    /// Message list in the original conversation order
    var items: [ForwardSharedItem] = []

    /// Total count, i.e. how many messages were selected
    var count: Int {
        items.count
    }

    var isEmpty: Bool {
        items.isEmpty
    }

    init(items: [ForwardSharedItem] = []) {
        self.items = items
    }

    /// Supports the single-message forwarding scenario
    init(singleItem: ForwardSharedItem) {
        self.items = [singleItem]
    }

    var firstItem: ForwardSharedItem? {
        items.first
    }
}
