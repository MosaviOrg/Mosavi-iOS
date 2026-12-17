//
//  ProfileEditCommon.swift
//  MOSS
//

import Foundation
import MossNostrKit

public enum ProfileEditError: Error {
    case nameInvalid
    case saveImage
    case uploadImage
    case createMetadataEvent
    case updateProfile
    
    var alertDescription: String {
        switch self {
        case .nameInvalid:
            return "sign_up_username_invalid_words".localized
        default:
            return "toast_network_error".localized
        }
    }
}

public enum ProfileEditTextType {
    case name
    case about
    case region
    
    var titleString: String {
        switch self {
        case .name:
            return "user_name_title".localized
        case .about:
            return "description_tips".localized
        case .region:
            return "region_tips".localized
        }
    }
    
    func textString(metadata: UserMetadata) -> String? {
        switch self {
        case .name:
            return metadata.userName
        case .about:
            return metadata.about
        case .region:
            return metadata.location
        }
    }
    
    func updateMetadata(_ metadata: UserMetadata, newValue: String) -> UserMetadata {
        var newMetadata = metadata
        switch self {
        case .name:
            newMetadata.userName = newValue
        case .about:
            newMetadata.about = newValue
        case .region:
            newMetadata.location = newValue
        }
        return newMetadata
    }
}
