//
//  MomentsPublishVideoPreviewCell.swift
//  MOSS
//

import JXPhotoBrowser
import MossClientCore
import AVFoundation
import SnapKit
import MossKit

class MomentsPublishVideoPreviewCell: JXPhotoBrowserImageCell {

    var disableAllGesture = false

    deinit {
        playerItemObservation?.invalidate()
        rateObserver?.invalidate()
        player.currentItem?.asset.cancelLoading()
        player.currentItem?.cancelPendingSeeks()
        player.cancelPendingPrerolls()
    }

    // MARK: Life Cycle

    override func constructSubviews() {
        super.constructSubviews()
        layer.addSublayer(playerLayer)
    }

    private func initPlayLayer() {
        if videoSize == .zero {
            playerLayer.frame = bounds
        } else {
            let playerWidth = bounds.width
            let playerHeight = CGFloat(Int(playerWidth * (videoSize.height / videoSize.width)))
            let y = (bounds.height - playerHeight) / 2.0
            playerLayer.frame = .init(x: 0, y: y, width: playerWidth, height: playerHeight)
        }
    }

    override func onDoubleTap(_ tap: UITapGestureRecognizer) {
        // Disable double tap
        return
    }

    override func onSingleTap(_ tap: UITapGestureRecognizer) {
        if disableAllGesture {
            return
        }
        playOrPauseVideo(play: !isPlaying)
    }

    override func onPan(_ pan: UIPanGestureRecognizer) {
        if disableAllGesture {
            return
        }
        super.onPan(pan)
    }

    func cellWillDisappear() {
        playOrPauseVideo(play: false)
    }

    // MARK: Video

    lazy var player = AVPlayer()
    lazy var playerLayer = AVPlayerLayer(player: player)

    func updateVideo(localVideoPathURL: URL?, videoURL: URL?, silentPlay: Bool = false) {
        if let localVideoPathURL,
           FileManager.default.fileExists(atPath: localVideoPathURL.path) {
            let item = AVPlayerItem(url: localVideoPathURL)
            player.replaceCurrentItem(with: item)
            setupPlayer()
        } else if let videoURL {
            let item = AVPlayerItem(url: videoURL)
            player.replaceCurrentItem(with: item)
            setupPlayer()
        }
        if silentPlay {
            player.volume = 0
        }
    }

    var videoSize: CGSize = .zero {
        didSet {
            initPlayLayer()
        }
    }

    var isPlaying: Bool {
        return player.rate != 0
    }

    func playOrPauseVideo(play: Bool) {
        if play {
            // Set up AVAudioSession
            setupAudioSession()

            if let currentItem = player.currentItem,
               CMTimeGetSeconds(currentItem.currentTime()) >= CMTimeGetSeconds(currentItem.duration) {
                player.seek(to: .zero) { [weak self] _ in
                    self?.player.play()
                }
            } else {
                player.play()
            }
        } else {
            player.pause()
        }
    }

    private var playerItemObservation: NSKeyValueObservation?
    private var rateObserver: NSKeyValueObservation?

    private func setupAudioSession() {
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playback, mode: .moviePlayback, options: [])
            try session.setActive(true)
        } catch {
            MSLogger.error("MomentsPublishVideoPreviewCell Failed to set up AVAudioSession: \(error)")
        }
    }

    private func setupPlayer() {
        // Observe rate change
        rateObserver = player.observe(\.rate, options: [.old, .new]) { [weak self] _, change in
            guard let self = self else { return }
            let newRate = change.newValue ?? 0
            let oldRate = change.oldValue ?? 0

            if newRate == 0 && oldRate != 0 {
                // Player paused
                self.playOrPauseVideo(play: true)
            }
        }
    }
}
