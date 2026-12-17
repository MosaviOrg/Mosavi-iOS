//
//  AccountSignUpViewModel+Avatar.swift
//  MOSS
//

import Foundation
import MossClientNet
import MossNostrKit

extension AccountSignUpViewModel: UploadImageService {
    var uploadKeyPair: KeyPair? {
        return keyPair
    }

    var uploadImage: UIImage? {
        return avatarImage
    }

    var uploadImagePath: URL? {
        return avatarImagePath
    }

    func trySaveAndUploadAvtar(completion: @escaping UploadImageCompletionBlock) {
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
