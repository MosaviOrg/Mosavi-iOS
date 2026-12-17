//
//  GroupChatEditInfoViewModel.swift
//  MOSS
//

import MossClientDB
import Foundation
import MossClientNet
import MossNostrKit

class GroupChatEditInfoViewModel {
    public enum EditError: LocalizedError {
        case saveImage
        case uploadImage
        case sendEvent
        case createGroupError(Error)
        case editMetadataError(Error)

        var errorDescription: String? {
            switch self {
            case .createGroupError(let err):
                return String(describing: err)
            case .editMetadataError(let err):
                return String(describing: err)
            default:
                return localizedDescription
            }
        }
    }
    typealias FinishBlock = (Result<GroupMetadataEntity?, EditError>) -> Void

    let keyPair: KeyPair

    init(keyPair: KeyPair) {
        self.keyPair = keyPair
    }

    /// Selected user from Group Create
    var selectedPubkeyList: [String]?

    /// Group id from Group Detail
    var groupId: String?
    var groupEntity: GroupMetadataEntity?

    private var avatarImage: UIImage?

    private var avatarImagePath: URL?

    var avatarImageURL: URL?

    var inputGroupName: String = ""

    var requireReview: Bool = false

    // MARK: Public

    public func updateAvatarImage(image: UIImage?) {
        guard let image = image else { return }
        avatarImage = image
        avatarImagePath = nil
        avatarImageURL = nil
        preuploadAvatarImage()
    }

    func updateAvatarImage(
        image: UIImage,
        completion: @escaping UploadImageCompletionBlock
    ) {
        let previousImage = avatarImage
        let previousImagePath = avatarImagePath
        let previousImageURL = avatarImageURL
        avatarImage = image
        avatarImagePath = nil
        avatarImageURL = nil
        preuploadAvatarImage { [weak self] result in
            DispatchQueue.asyncMain {
                guard let self else { return }
                if case .failure = result {
                    self.avatarImage = previousImage
                    self.avatarImagePath = previousImagePath
                    self.avatarImageURL = previousImageURL
                }
                completion(result)
            }
        }
    }

    private var finishBlock: FinishBlock?

    public func finishEdit(completion: @escaping FinishBlock) {
        if avatarImage == nil || avatarImageURL != nil {
            // Not set avatar, or already uploaded image
            sendGroupEvent(completion: completion)
        } else {
            self.finishBlock = completion
            // Retry upload, if upload avatar failed
            if uploadAvatarCompletion == nil {
                preuploadAvatarImage()
            }
        }
    }

    // MARK: - Private

    private var uploadAvatarCompletion: UploadImageCompletionBlock?
    private func preuploadAvatarImage(completion: UploadImageCompletionBlock? = nil) {
        uploadAvatarCompletion = nil
        uploadAvatarCompletion = { [weak self] result in
            DispatchQueue.asyncMain {
                guard let self else { return }
                switch result {
                case .success:
                    // Directly send metadata if already click signup button
                    if let finishBlock = self.finishBlock {
                        self.sendGroupEvent(completion: finishBlock)
                    }
                case .failure:
                    // Upload error, finish completion, if already click signup button
                    if let finishBlock = self.finishBlock {
                        finishBlock(.failure(EditError.uploadImage))
                    }
                }
                completion?(result)
                self.uploadAvatarCompletion = nil
            }
        }
        if let uploadAvatarCompletion {
            trySaveAndUploadAvatar(completion: uploadAvatarCompletion)
        }
    }

    private func sendGroupEvent(completion: @escaping FinishBlock) {
        if groupId?.isEmpty == false {
            sendGroupEditEvent(completion: completion)
        } else {
            sendGroupCreateEvent(completion: completion)
        }
    }

    private func sendGroupCreateEvent(completion: @escaping FinishBlock) {
        // send group create event
        guard let selectedPubkeyList else {
            return
        }
        Task {
            do {
                let entity = try await groupService?.createGroupV2(
                    name: inputGroupName,
                    avatarURL: avatarImageURL,
                    members: selectedPubkeyList,
                    requireReview: requireReview
                )
                DispatchQueue.asyncMain {
                    completion(.success(entity))
                }
            } catch {
                DispatchQueue.asyncMain {
                    completion(.failure(.createGroupError(error)))
                }
            }
        }
    }

    private func sendGroupEditEvent(completion: @escaping FinishBlock) {
        // send group edit event
        guard let groupId else {
            return
        }
        Task {
            do {
                var newName: String?
                // Only pass the new name if it changed
                if let groupEntity, groupEntity.name != inputGroupName {
                    newName = inputGroupName
                }
                var newAvatarURL: URL?
                // Only pass the new avatar URL if it changed
                if let groupEntity, groupEntity.avatarURL != self.avatarImageURL {
                    newAvatarURL = self.avatarImageURL
                }
                // No changes, return success directly
                if newName == nil && newAvatarURL == nil {
                    DispatchQueue.asyncMain {
                        completion(.success(nil))
                    }
                } else {
                    let entity = try await groupService?.updateMetadataInfoV2(
                        id: groupId,
                        name: newName,
                        avatarURL: newAvatarURL
                    )
                    DispatchQueue.asyncMain {
                        completion(.success(entity))
                    }
                }
            } catch {
                ChatELog("sendGroupEditEvent error: \(error)")
                DispatchQueue.asyncMain {
                    completion(.failure(.editMetadataError(error)))
                }
            }
        }

    }
}

extension GroupChatEditInfoViewModel: UploadImageService {
    var uploadKeyPair: KeyPair? {
        return keyPair
    }

    var uploadImage: UIImage? {
        return avatarImage
    }

    var uploadImagePath: URL? {
        return avatarImagePath
    }

    func trySaveAndUploadAvatar(completion: @escaping UploadImageCompletionBlock) {
        // Cache avatar into sandbox
        saveImageToDisk { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let filePath):
                avatarImagePath = filePath
                // Avatar upload
                uploadImage { [weak self] result in
                    guard let self else { return }
                    switch result {
                    case .success(let url):
                        avatarImageURL = url
                        // Async load avatarImageURL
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
