//
//  ProfileEditViewModel+Avatar.swift
//  MOSS
//

import MossClientUI
import Foundation
import MossClientNet
import MossNostrKit
import UIKit

// MARK: - Avatar
extension ProfileEditViewModel {

    func editAvatarAction(avatarImage: UIImage?) {
        guard let account else { return }
        let avatarDetailVC = ImageEditPreviewViewController(
            pictureURL: account.metadata?.pictureURL,
            defaultImage: avatarImage ?? .defaultAvatar,
            targetImageSize: .avatar
        )
        avatarDetailVC.finishBlock = { [weak self, weak avatarDetailVC] image in
            guard let self else { return }
            guard let avatarDetailVC else { return }
            if NetworkTool.isReachability(showToast: true) {
                avatarDetailFinish(image, avatarDetailVC)
            }
        }
        profileEditVC?.navigationController?.pushViewController(avatarDetailVC, animated: true)
    }

    private func avatarDetailFinish(_ image: UIImage, _ avatarDetailVC: ImageEditPreviewViewController) {
        newAvatarImage = image
        beginLoading(from: avatarDetailVC)
        // Save locally + upload the image
        trySaveAndUploadAvatar { [weak self, weak avatarDetailVC] result in
            // avatarDetailVC may be destroyed while loading, in which case there is no need to upload metadata
            guard let self else { return }
            guard let avatarDetailVC else { return }
            saveAndUploadAvatarFinish(result, avatarDetailVC)
        }
    }

    private func saveAndUploadAvatarFinish(_ result: Result<URL, ProfileEditError>, _ avatarDetailVC: ImageEditPreviewViewController) {
        switch result {
        case .success(let url):
            guard let account else { return }
            let newMetadata = account.metadata
            guard var newMetadata else { return }
            newMetadata.pictureURL = url
            updateMetadata(newMetadata: newMetadata) { [weak self, weak avatarDetailVC] result in
                guard let self else { return }
                guard let avatarDetailVC else { return }
                endLoading()
                switch result {
                case .success:
                    // After the metadata is updated successfully, update the image
                    avatarDetailVC.updateAvatar(avatarImage: newAvatarImage)
                    showToast(from: avatarDetailVC, result: .success(nil))
                case .failure(let error):
                    showToast(from: avatarDetailVC, result: .failure(error))
                }
            }
        case .failure(let error):
            endLoading()
            showToast(from: avatarDetailVC, result: .failure(error))
        }
    }
}

// MARK: - UploadImageService
extension ProfileEditViewModel: UploadImageService {
    var uploadKeyPair: KeyPair? {
        return keyPair
    }

    var uploadImage: UIImage? {
        return newAvatarImage
    }

    var uploadImagePath: URL? {
        return avatarImagePath
    }

    typealias CompletionBlock = ((Result<URL, ProfileEditError>) -> Void)
    private func trySaveAndUploadAvatar(completion: @escaping CompletionBlock) {
        // Cache the avatar
        saveImageToDisk { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let filePath):
                avatarImagePath = filePath
                // Image upload
                uploadImage { result in
                    switch result {
                    case .success(let url):
                        // Async load web image
                        ImageTool.loadWebImage(imageUrl: url)
                        completion(.success(url))
                    case .failure:
                        DispatchQueue.asyncMain {
                            completion(.failure(.uploadImage))
                        }
                    }
                }
            case .failure:
                DispatchQueue.asyncMain {
                    completion(.failure(.saveImage))
                }
            }
        }
    }
}
