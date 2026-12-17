//
//  CallVideoRendererView.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit
import StreamVideo
import StreamVideoSwiftUI
import UIKit

/// Shows the current participant's video track using Stream's official VideoRenderer.
final class CallVideoRendererView: BaseView {
    /// The video source currently rendered; nil detaches the track and clears the picture.
    private(set) var source: StreamCallVideoSource?
    /// Serially handles all WebRTC renderer binding changes, ensuring the old track is detached before binding a new one when migrating across pages.
    private static let trackBindingQueue = DispatchQueue(label: "com.moss.call.video-renderer.binding")

    // MARK: - Video Configuration

    /// Updates the participant video, crop mode and mirror state.
    func update(
        source newSource: StreamCallVideoSource?,
        contentMode: UIView.ContentMode = .scaleAspectFill,
        isMirrored: Bool = false
    ) {
        updateBinding(to: newSource)
        source = newSource
        videoRenderer.videoContentMode = contentMode
        transform = isMirrored ? CGAffineTransform(scaleX: -1, y: 1) : .identity
        isHidden = newSource == nil
    }

    /// Detaches the current track and hides the render layer, so a reused page does not show the last frame of the previous call.
    func clear() {
        updateBinding(to: nil)
        source = nil
        transform = .identity
        isHidden = true
    }

    /// Updates the renderer binding by track instance; for the same track only page properties are refreshed, without detaching and adding again.
    private func updateBinding(to newSource: StreamCallVideoSource?) {
        let currentTrack = source?.participant.track
        let newTrack = newSource?.participant.track
        guard currentTrack !== newTrack else {
            return
        }

        if let currentTrack {
            // Stream 1.55 reuses the local track and also caches bound tracks inside VideoRenderer.
            // An old renderer removed directly from the RTCVideoTrack cannot be reused again, otherwise the SDK wrongly assumes it is already bound.
            let previousRenderer = videoRenderer
            let nextRenderer = replaceVideoRenderer()
            Self.trackBindingQueue.async {
                currentTrack.remove(previousRenderer)
                if let newTrack {
                    newTrack.add(nextRenderer)
                }
            }
        } else if let newTrack {
            // When recovering from an empty source, use the already reset renderer and share the same serial queue with the unbind operation.
            let currentRenderer = videoRenderer
            Self.trackBindingQueue.async {
                newTrack.add(currentRenderer)
            }
        }
    }

    /// Replaces the old instance with a new renderer that has never bound a track, to avoid keeping internal track state and the last frame from before closing.
    private func replaceVideoRenderer() -> VideoRenderer {
        videoRenderer.removeFromSuperview()
        let newRenderer = VideoRenderer(frame: .zero)
        addSubview(newRenderer)
        newRenderer.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        videoRenderer = newRenderer
        return newRenderer
    }

    // MARK: - BaseView

    override func setupSubviews() {
        addSubview(videoRenderer)
    }

    override func buildConstraints() {
        videoRenderer.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    // MARK: - view

    /// UIKit video renderer provided by StreamVideoSwiftUI.
    private lazy var videoRenderer: VideoRenderer = {
        VideoRenderer(frame: .zero)
    }()
}
