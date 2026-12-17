//
//  AccountSignUpViewModel.swift
//  MOSS
//

import MossClientNet

import MossClientDB
import MossClientRelay
import Combine
import Foundation
import MossNostrKit

public enum SignUpError: Error {
    case invalidKeyPair
    case nameInvalid
    case saveImage
    case uploadImage
    case createMetadataEvent
    case createProfile

    var alertDescription: String {
        switch self {
        case .nameInvalid:
            return "sign_up_username_invalid_words".localized
        default:
            return "sign_up_failed_toast".localized
        }
    }
}

/// Sign-up page ViewModel; globally unique
class AccountSignUpViewModel {
    typealias FinishBlock = ((Result<UserAccount, SignUpError>) -> Void)

    /// User signup keyPair
    let keyPair: KeyPair?
    init() {
        keyPair = KeyPair()
    }

    // MARK: Property

    private(set) var avatarImage: UIImage?

    /// Local cache path after capturing or picking an image
    internal var avatarImagePath: URL?

    /// Image URL after a successful upload
    internal var avatarImageURL: URL?

    @Published var inputUserName: String?
    @Published var inputBio: String?
    @Published var genderType: UserGender = .none
    @Published var inputRegion: String?

    var userNameValid: Bool = false

    private var historyEventTaskManager: HistoryEventTaskManager?

    // MARK: Public

    public func updateAvatarImage(image: UIImage?) {
        guard let image = image else { return }
        avatarImage = image
        avatarImagePath = nil
        avatarImageURL = nil
        preuploadAvatarImage()
    }

    /// Finish signup after click NextButton
    public func finishSignUp(completion: @escaping FinishBlock) async {
        guard verifySensitiveContent(inputUserName) else {
            completion(.failure(.nameInvalid))
            return
        }
        guard let keyPair else {
            completion(.failure(.invalidKeyPair))
            return
        }
        historyEventTaskManager = try? HistoryEventTaskManager(keyPair: keyPair, from: .signup)

        _ = try? await historyEventTaskManager?.startTasks()

        signUp { [weak self] result in
            self?.historyEventTaskManager = nil
            DispatchQueue.main.async {
                completion(result)
            }
        }
    }

    // MARK: Private

    private var signUpCompletion: FinishBlock?

    /// Signup workflow
    /// - Not set avatar: Create profile
    /// - Avatar upload success: Create profile
    /// - Avatar uploading: Set signUpCompletion, waiting uploading
    /// - Avatar upload failed: Retry preupload avatar image
    private func signUp(completion: @escaping FinishBlock) {
        // If not set avatarImage
        guard avatarImage != nil else {
            tryCreateMyProfile(completion: completion)
            return
        }
        if avatarImageURL != nil {
            // Set avatarImage, and already finish upload
            self.signUpCompletion = nil
            tryCreateMyProfile(completion: completion)
        } else {
            // Set avatarImage, but not finish upload
            self.signUpCompletion = completion
            // Retry upload, if upload avatar failed
            if uploadAvatarCompletion == nil {
                preuploadAvatarImage()
            }
        }
    }

    private var uploadAvatarCompletion: UploadImageCompletionBlock?
    private func preuploadAvatarImage() {
        uploadAvatarCompletion = nil
        uploadAvatarCompletion = { [weak self] result in
            guard let self else { return }
            switch result {
            case .success:
                // Directly send metadata if already click signup button
                if let signUpCompletion = self.signUpCompletion {
                    self.tryCreateMyProfile(completion: signUpCompletion)
                }
            case .failure:
                // Upload error, finish completion, if already click signup button
                if let signUpCompletion = self.signUpCompletion {
                    signUpCompletion(.failure(.uploadImage))
                }
            }
            self.uploadAvatarCompletion = nil
        }
        if let uploadAvatarCompletion {
            trySaveAndUploadAvtar(completion: uploadAvatarCompletion)
        }
    }

    // Create profile
    func tryCreateMyProfile(completion: @escaping FinishBlock) {
        guard let keyPair else {
            completion(.failure(.invalidKeyPair))
            return
        }
        createMyProfile { result in
            switch result {
            case .success(var metadata):
                metadata.pubkey = keyPair.publicKeyHex
                let userAccount = UserAccount(keyPair: keyPair, metadata: metadata)
                // Inser UserMetadata to DB
                UserMetadataOpr.shared.updateMetadataIntoDb(pubkey: keyPair.publicKeyHex, metadata: metadata, isNotify: false)
                completion(.success(userAccount))
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
}

// MARK: - CustomStringConvertible
extension AccountSignUpViewModel: CustomStringConvertible {
    var description: String {
        var dict = [String: Any]()
        dict["avatarImage"] = avatarImage?.description
        dict["avatarImagePath"] = avatarImagePath
        dict["avatarImageURL"] = avatarImageURL
        dict["inputUserName"] = inputUserName
        dict["inputBio"] = inputBio
        dict["genderType"] = genderType.rawValue
        dict["inputRegion"] = inputRegion
        return dict.jsonString ?? ""
    }
}

// MARK: - User Profile
extension AccountSignUpViewModel {

    private func createMyProfile(completion: @escaping ((Result<UserMetadata, SignUpError>) -> Void)) {
        guard let keyPair else {
            completion(.failure(.invalidKeyPair))
            return
        }
        let metadata = convertToMetadata()
        let event: NostrEvent
        do {
            event = try SendMetadata.generateEvent(metadata: metadata, keyPair: keyPair)
        } catch {
            AccountELog("AccountSignUpViewModel create metadata event error: \(error)")
            completion(.failure(.createMetadataEvent))
            return
        }

        Task {
            do {
                let apiService = MossApiService(keyPair: keyPair)
                let params = UserProfileRequestParams(metadata: event)
                try await apiService.createMyProfile(params: params)
                AccountILog("AccountSignUpViewModel createMyProfile success eventId: \(event.id)")
                completion(.success(metadata))
            } catch {
                AccountELog("AccountSignUpViewModel createMyProfile error: \(error)")
                completion(.failure(.createProfile))
            }
        }
    }

    private func convertToMetadata() -> UserMetadata {
        let name = inputUserName?.trimmed
        let about = inputBio?.trimmed
        var metadata = UserMetadata(
            name: name,
            about: about,
            pictureURL: avatarImageURL,
            displayName: name
        )
        metadata.gender = genderType
        metadata.location = inputRegion
        return metadata
    }
}
