//
//  CallAudioDevice+View.swift
//  MOSS
//

import UIKit

extension CallAudioDevice {
    /// Returns the icon in the call control bar corresponding to the current system audio output.
    var displayIcon: UIImage {
        switch self {
        case .bluetooth, .wired:
            return .callControlSoundBluetooth
        case .speakerphone:
            return .callControlSoundEnable
        case .earpiece:
            return .callControlSoundEarpiece
        }
    }
}
