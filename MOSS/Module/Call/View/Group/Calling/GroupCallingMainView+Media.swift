//
//  GroupCallingMainView+Media.swift
//  MOSS
//

import Foundation

extension GroupCallingMainView {
    /// Refreshes the video, mirroring and mute icon from the data of the current main picture member.
    func updateVideo() {
        guard let member = mainMember else {
            mainVideoView.clear()
            voiceImageView.isHidden = true
            return
        }
        // When the track is empty, unbind the video; applies to waiting to join, camera off or page hidden.
        mainVideoView.update(source: member.videoSource, isMirrored: member.isMirrored)
        // A waiting member has not entered the Stream call yet, so the microphone state is not shown.
        voiceImageView.isHidden = member.microphoneEnabled || member.status == .waiting
    }
}
