//
//  QRScannerError.swift
//  MOSS
//
// Copy and modify from: https://github.com/mercari/QRScanner
// Copyright (c) 2019 Mercari, Inc. Licensed under the MIT License; see THIRD_PARTY_NOTICES.md.

import Foundation
import AVFoundation

public enum QRScannerError: Error {
    case unauthorized(AVAuthorizationStatus)
    case deviceFailure(DeviceError)
    case readFailure
    case unknown

    public enum DeviceError {
        case deviceUnavailable
        case videoUnavailable
        case inputInvalid
        case metadataOutputFailure
        case videoDataOutputFailure
    }
}
