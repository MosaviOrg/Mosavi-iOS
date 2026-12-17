//
//  GroupCallingMainView+Camera.swift
//  MOSS
//

import AVFoundation

extension GroupCallingMainView {

    func setupCameraView() {
        guard let cameraBackView, let cameraView else { return }
        cameraView.removeFromSuperview()
        cameraView.frame = cameraBackView.bounds
        cameraBackView.addSubview(cameraView)
    }

    func removeCameraView() {
        cameraView?.stopCamera()
        cameraView?.removeFromSuperview()
        cameraView = nil
    }

    /// Idempotently updates the local preview before joining, to avoid creating a capture session repeatedly when members or the page refresh.
    /// - Parameters:
    ///   - enabled: Whether to show the independent preview at this device's member position.
    ///   - cameraPosition: The front or back camera orientation currently saved by the Session.
    func updateCameraPreview(enabled: Bool, cameraPosition: CallCameraPosition) {
        // After this device joins, only the Stream SDK track may be shown, and the independent capture is no longer kept.
        guard enabled, !isCalling else {
            removeCameraView()
            return
        }

        let targetPosition: AVCaptureDevice.Position = cameraPosition == .front ? .front : .back
        if let cameraView {
            // When the user switches cameras, reuse the running capture session and do not rebuild the preview view.
            cameraView.updateCameraPosition(targetPosition)
            setupCameraView()
            return
        }

        cameraView = CallWaitingCameraView(cameraPosition: targetPosition)
        setupCameraView()
    }
}
