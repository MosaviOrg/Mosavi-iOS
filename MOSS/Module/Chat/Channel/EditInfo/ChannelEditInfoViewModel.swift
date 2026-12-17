//
//  ChannelEditInfoViewModel.swift
//  MOSS
//

import MossClientDB
import Foundation
import MossClientNet
import UIKit
import MossNostrKit

final class ChannelEditInfoViewModel {

    enum EditError: LocalizedError {
        case invalidInput
        case saveImage
        case uploadImage
        case serviceNotReady
        case createChannelError(Error)
        case editChannelError(Error)

        var errorDescription: String? {
            switch self {
            case .invalidInput:
                return "Channel name cannot be empty"
            case .saveImage:
                return "Failed to save channel avatar"
            case .uploadImage:
                return "Failed to upload channel avatar"
            case .serviceNotReady:
                return "Channel service is not initialized"
            case .createChannelError(let error):
                return error.localizedDescription
            case .editChannelError(let error):
                return error.localizedDescription
            }
        }
    }

    typealias FinishBlock = (Result<ChannelMetadataEntity?, EditError>) -> Void

    let keyPair: KeyPair
    var channelId: String?
    var channelEntity: ChannelMetadataEntity?

    init(keyPair: KeyPair) {
        self.keyPair = keyPair
    }

    /// Draft data (temporary storage for page input)
    var inputChannelName: String = ""
    var inputChannelIntroduction: String = ""
    private(set) var avatarPreviewImage: UIImage?

    private var avatarImage: UIImage?
    private var avatarImagePath: URL?
    var avatarImageURL: URL?

    func prepareForEditIfNeeded() {
        guard let channelId else { return }
        guard let entity = ChannelMetadataOpr.shared.find(id: channelId) else { return }
        channelEntity = entity
        inputChannelName = entity.name
        inputChannelIntroduction = entity.introduction ?? ""
        avatarImageURL = entity.avatarURL
    }

    func updateDraft(name: String?, introduction: String?) {
        inputChannelName = name ?? ""
        inputChannelIntroduction = introduction ?? ""
    }

    func updateAvatarImage(image: UIImage?) {
        guard let image else { return }
        avatarPreviewImage = image
        avatarImage = image
        avatarImagePath = nil
        avatarImageURL = nil
        preuploadAvatarImage()
    }

    func updateAvatarImage(
        image: UIImage,
        completion: @escaping UploadImageCompletionBlock
    ) {
        let previousPreviewImage = avatarPreviewImage
        let previousImage = avatarImage
        let previousImagePath = avatarImagePath
        let previousImageURL = avatarImageURL
        avatarPreviewImage = image
        avatarImage = image
        avatarImagePath = nil
        avatarImageURL = nil
        preuploadAvatarImage { [weak self] result in
            DispatchQueue.asyncMain {
                guard let self else { return }
                if case .failure = result {
                    self.avatarPreviewImage = previousPreviewImage
                    self.avatarImage = previousImage
                    self.avatarImagePath = previousImagePath
                    self.avatarImageURL = previousImageURL
                }
                completion(result)
            }
        }
    }

    private var finishBlock: FinishBlock?
    private var uploadAvatarCompletion: UploadImageCompletionBlock?

    func finishEdit(completion: @escaping FinishBlock) {
        let channelName = inputChannelName.trimmed
        guard !channelName.isEmpty else {
            completion(.failure(.invalidInput))
            return
        }
        if avatarImage == nil || avatarImageURL != nil {
            sendChannelEvent(completion: completion)
        } else {
            // Avatar selected but not yet uploaded: hold the completion first, then continue the submit flow automatically once the upload finishes
            finishBlock = completion
            if uploadAvatarCompletion == nil {
                preuploadAvatarImage()
            }
        }
    }

    private func preuploadAvatarImage(completion: UploadImageCompletionBlock? = nil) {
        uploadAvatarCompletion = nil
        uploadAvatarCompletion = { [weak self] result in
            guard let self else { return }
            switch result {
            case .success:
                if let finishBlock = self.finishBlock {
                    sendChannelEvent(completion: finishBlock)
                }
            case .failure:
                if let finishBlock = self.finishBlock {
                    finishBlock(.failure(.uploadImage))
                }
            }
            completion?(result)
            self.uploadAvatarCompletion = nil
            self.finishBlock = nil
        }
        if let uploadAvatarCompletion {
            trySaveAndUploadAvatar(completion: uploadAvatarCompletion)
        }
    }

    private func sendChannelEvent(completion: @escaping FinishBlock) {
        if channelId?.isEmpty == false {
            sendChannelEditRequest(completion: completion)
        } else {
            sendChannelCreateRequest(completion: completion)
        }
    }

    private func sendChannelCreateRequest(completion: @escaping FinishBlock) {
        guard channelService != nil else {
            completion(.failure(.serviceNotReady))
            return
        }
        let channelName = inputChannelName.trimmed
        let channelIntroduction = inputChannelIntroduction.trimmed.nilIfEmpty
        Task {
            do {
                let entity = try await channelService?.createChannel(
                    name: channelName,
                    avatarURL: avatarImageURL,
                    introduction: channelIntroduction
                )
                DispatchQueue.asyncMain {
                    completion(.success(entity))
                }
            } catch {
                DispatchQueue.asyncMain {
                    completion(.failure(.createChannelError(error)))
                }
            }
        }
    }

    private func sendChannelEditRequest(completion: @escaping FinishBlock) {
        guard let channelId else {
            completion(.failure(.invalidInput))
            return
        }
        guard channelService != nil else {
            completion(.failure(.serviceNotReady))
            return
        }
        let channelName = inputChannelName.trimmed
        let channelIntroduction = inputChannelIntroduction.trimmed.nilIfEmpty
        Task {
            do {
                let entity = try await channelService?.updateChannelMetadata(
                    id: channelId,
                    name: channelName,
                    avatarURL: avatarImageURL,
                    introduction: channelIntroduction
                )
                DispatchQueue.asyncMain {
                    completion(.success(entity))
                }
            } catch {
                DispatchQueue.asyncMain {
                    completion(.failure(.editChannelError(error)))
                }
            }
        }
    }
}

extension ChannelEditInfoViewModel: UploadImageService {
    var uploadKeyPair: KeyPair? {
        keyPair
    }

    var uploadImage: UIImage? {
        avatarImage
    }

    var uploadImagePath: URL? {
        avatarImagePath
    }

    func trySaveAndUploadAvatar(completion: @escaping UploadImageCompletionBlock) {
        saveImageToDisk { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let filePath):
                avatarImagePath = filePath
                uploadImage { [weak self] uploadResult in
                    guard let self else { return }
                    switch uploadResult {
                    case .success(let url):
                        avatarImageURL = url
                        ImageTool.loadWebImage(imageUrl: url)
                        completion(.success(url))
                    case .failure:
                        completion(.failure(.uploadFailed))
                    }
                }
            case .failure:
                completion(.failure(.saveDisk))
            }
        }
    }
}

private extension String {
    var nilIfEmpty: String? {
        isEmpty ? nil : self
    }
}
