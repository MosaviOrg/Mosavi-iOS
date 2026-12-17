//
//  ProfileEditViewModel.swift
//  MOSS
//

import MossClientUI
import MossClientNet

import MossClientDB
import MossClientRelay
import Foundation
import MossNostrKit

class ProfileEditViewModel {
    // MARK: Property
    var account: UserAccount? {
        return AccountServiceInstance()?.userAccount
    }
    var keyPair: KeyPair? {
        return AccountServiceInstance()?.keyPair
    }
    weak var profileEditVC: MyProfileEditViewController?

    private var loadingAlert: MSAlert?
    var newAvatarImage: UIImage?
    var avatarImagePath: URL?

    // MARK: Init
    convenience init(with profileEditVC: MyProfileEditViewController?) {
        self.init()
        self.profileEditVC = profileEditVC
    }

    // MARK: Public
    func editNameAction() {
        editTextAction(type: .name)
    }

    func editGenderAction() {
        guard let account else { return }
        guard let gender = account.metadata?.gender else { return }
        let vc = GenderSelectSheetViewController.default(genderType: .init(rawValue: gender.rawValue)!)
        vc.doneBlock = { [weak self] genderType in
            guard let self else { return }
            let newMetadata = account.metadata
            guard var newMetadata else { return }
            guard NetworkTool.isReachability(showToast: true) else {
                return
            }
            beginLoading(from: profileEditVC)
            newMetadata.gender = UserGender(rawValue: genderType.rawValue)!
            updateMetadata(newMetadata: newMetadata) { [weak self] result in
                guard let self else { return }
                endLoading()
                switch result {
                case .success:
                    showToast(result: .success(nil))
                case .failure(let error):
                    showToast(result: .failure(error))
                }
            }
        }
        profileEditVC?.present(vc, animated: true)
    }

    func editAboutAction() {
        editTextAction(type: .about)
    }

    func editRegionAction() {
        editTextAction(type: .region)
    }

    private func editTextAction(type: ProfileEditTextType) {
        guard let account else { return }
        guard let metadata = account.metadata else { return }
        let editTextVC = ProfileEditTextViewController(titleStr: type.titleString, oldTextStr: type.textString(metadata: metadata))
        editTextVC.enableTextCheck = type == .name
        editTextVC.enableTextReturn = type == .about
        if type == .name {
            editTextVC.maxLength = UserNameMaxLength
        }
        editTextVC.doneBlock = { [weak self, weak editTextVC] str in
            guard let self else { return }
            guard let editTextVC else { return }
            guard let metadata = account.metadata else { return }
            if type == .name && !verifySensitiveContent(str) {
                /* Check whether it contains sensitive words */
                MSAlert.showToast(title: "universal_name_cannot_contain_mosavi".localized)
                return
            }
            // Loading in EditText VC
            beginLoading(from: editTextVC)
            let newMetadata = type.updateMetadata(metadata, newValue: str)
            updateMetadata(newMetadata: newMetadata) { [weak self, weak editTextVC] result in
                guard let self else { return }
                guard let editTextVC else { return }
                endLoading()
                switch result {
                case .success:
                    // Update succeeded; show the toast after dismissing editTextVC
                    editTextVC.dismiss(animated: true) { [weak self] in
                        guard let self else { return }
                        showToast(result: .success(nil))
                    }
                case .failure(let error):
                    // Update failed; stay on editTextVC and show the toast
                    showToast(from: editTextVC, result: .failure(error))
                }
            }
        }
        profileEditVC?.present(editTextVC, animated: true)
    }
}

// - MARK: Profile Update
extension ProfileEditViewModel {

    func beginLoading(from: UIViewController? = nil) {
        guard let profileEditVC else { return }
        let fromVC = from ?? profileEditVC
        let alert = MSAlert.loadingToast(from: fromVC)
        alert.presentAlert()
        loadingAlert = alert
    }

    func endLoading() {
        loadingAlert?.dismissAlert()
        loadingAlert = nil
    }

    func showToast(from: UIViewController? = nil, result: Result<Any?, ProfileEditError>) {
        guard let profileEditVC else { return }
        let fromVC = from ?? profileEditVC
        var title: String
        switch result {
        case .success:
            title = "universal_succeed".localized
        case .failure(let error):
            title = error.alertDescription
        }
        let alert = MSAlert(with: .default().setTitle(title).setFrom(fromVC))
        alert.presentAlert()
    }

    /// Updates the local cache
    private func updateUserAccount(newMetadata: UserMetadata) {
        AccountServiceInstance()?.updateUserMetadata(metadata: newMetadata)
    }

    /// Calls the API to update the user profile; the server publishes the metadata event to the relay
    func updateMetadata(newMetadata: UserMetadata, completion: ((Result<UserMetadata, ProfileEditError>) -> Void)? = nil) {
        guard let keyPair else {
            completion?(.failure(.updateProfile))
            return
        }
        var newMetadata = newMetadata
        newMetadata.createdAt = Int64(Date().currentTimestamp)

        let event: NostrEvent
        do {
            event = try SendMetadata.generateEvent(metadata: newMetadata, keyPair: keyPair)
        } catch {
            AccountELog("ProfileEditViewModel create metadata event error: \(error)")
            completion?(.failure(.createMetadataEvent))
            return
        }

        Task { [weak self] in
            guard let self else { return }
            do {
                let apiService = MossApiService(keyPair: keyPair)
                let params = UserProfileRequestParams(metadata: event)
                try await apiService.updateMyProfile(params: params)
                AccountILog("ProfileEditViewModel updateMyProfile success eventId: \(event.id)")
                UserMetadataOpr.shared.updateMetadataIntoDb(pubkey: keyPair.publicKeyHex, metadata: newMetadata)
                DispatchQueue.asyncMain {
                    self.updateUserAccount(newMetadata: newMetadata)
                    completion?(.success(newMetadata))
                }
            } catch {
                AccountELog("ProfileEditViewModel updateMyProfile error: \(error)")
                DispatchQueue.asyncMain {
                    completion?(.failure(.updateProfile))
                }
            }
        }
    }
}
