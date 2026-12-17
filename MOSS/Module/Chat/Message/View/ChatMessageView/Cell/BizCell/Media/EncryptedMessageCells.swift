//
//  EncryptedMessageCells.swift
//  MOSS
//

import MossKit
import MossClientCore
import SDWebImage

/// The encrypted image message reuses the image cell layout and only adds the thumbnail download logic.
final class ChatMessageEncryptedImageCell: ChatMessageImageCell {
    override func prepareForReuse() {
        msgImageView.msgImageView.sd_cancelCurrentImageLoad()
        super.prepareForReuse()
    }

    override func loadRemoteThumbnail(with imageModel: MessageImageModel) {
        guard let imageModel = imageModel as? EncryptedImageMessageModel else {
            super.loadRemoteThumbnail(with: imageModel)
            return
        }
        guard let thumbURL = imageModel.encryptedThumbImageURL,
              let context = imageModel.encryptedThumbImageContext else {
            msgImageView.status = .failed
            return
        }

        // Without a cache, an encrypted image must download the thumbnail with a decryption context.
        msgImageView.status = .loading
        let messageID = imageModel.messageID
        accessibilityIdentifier = messageID
        msgImageView.msgImageView.sd_setImage(with: thumbURL, placeholderImage: nil, context: context, progress: nil, completed: { [weak self] image, error, _, url in
            guard let self, self.accessibilityIdentifier == messageID, url == thumbURL else {
                return
            }
            if image != nil && error == nil {
                self.msgImageView.status = .success
            } else {
                self.msgImageView.status = .failed
                MSLogger.error("Encrypted image thumbnail download failed: \(String(describing: error))", category: .network)
            }
        })
    }
}

/// The encrypted video message reuses the video cell layout and only adds the cover download logic.
final class ChatMessageEncryptedVideoCell: ChatMessageVideoCell {
    override func prepareForReuse() {
        coverImageView.sd_cancelCurrentImageLoad()
        super.prepareForReuse()
    }

    override func loadRemoteOrGeneratedCover(with videoModel: MessageVideoModel) {
        guard let videoModel = videoModel as? EncryptedVideoMessageModel else {
            super.loadRemoteOrGeneratedCover(with: videoModel)
            return
        }

        // The encrypted video cover comes from a separately uploaded thumbnail; without a cache it is downloaded and decrypted.
        coverImageView.isHidden = true
        let messageID = videoModel.messageID
        accessibilityIdentifier = messageID
        guard let coverURL = videoModel.encryptedCoverImageURL,
              let context = videoModel.encryptedCoverImageContext else {
            return
        }
        coverImageView.sd_setImage(with: coverURL, placeholderImage: nil, context: context, progress: nil, completed: { [weak self] image, error, _, url in
            guard let self, self.accessibilityIdentifier == messageID, url == coverURL else {
                return
            }
            if image != nil && error == nil {
                self.coverImageView.isHidden = false
            } else {
                self.coverImageView.isHidden = true
                MSLogger.error("Encrypted video cover download failed: \(String(describing: error))", category: .network)
            }
        })
    }
}

/// The encrypted voice message reuses the regular voice cell; it only distinguishes modelType and allows future extension.
final class ChatMessageEncryptedVoiceCell: ChatMessageVoiceCell {}

/// The encrypted file message reuses the regular file cell; it only distinguishes modelType and allows future extension.
final class ChatMessageEncryptedFileCell: ChatMessageFileCell {}
